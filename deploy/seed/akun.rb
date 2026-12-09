# frozen_string_literal: true

# School accounts from deploy/data/akun.csv (mounted at /data): the admin,
# teachers and students, plus one course for user testing, built from the
# general template with a few activities to try. Run `python akun.py` first:
# it gives every row a password.
#
# Safe to re-run: new rows are added and names follow the file, but a
# password is only set when an account is created, so one its owner has
# since changed is never overwritten. Course activities are only added when
# the course is first created.

require "csv"

CSV_FILE = "/data/akun.csv"
COURSE_CODE = "UJI-LMS"
COURSE_NAME = "Uji Coba LMS"

# Must match display_name in deploy/akun.py.
def display_name(name)
  name = name.to_s.squish
  (name == name.upcase) ? name.split.map(&:capitalize).join(" ") : name
end

abort "#{CSV_FILE} tidak ada: salin deploy/data/akun.csv ke server dulu" unless File.exist?(CSV_FILE)
text = File.read(CSV_FILE, encoding: "bom|utf-8")
first = text.lines.first.to_s
rows = CSV.parse(text, headers: true, col_sep: (first.count(";") > first.count(",")) ? ";" : ",").map do |r|
  r.to_h.transform_values { |v| v.to_s.strip }
end
bad_role = rows.reject { |r| %w[admin guru siswa].include?(r["peran"]) }
abort "peran tidak dikenal untuk: #{bad_role.map { |r| r["login"] }.join(", ")}" if bad_role.any?
no_password = rows.select { |r| r["kata_sandi"].empty? }
abort "kata sandi kosong untuk: #{no_password.map { |r| r["login"] }.join(", ")}; jalankan python akun.py dulu" if no_password.any?

root = Account.default
created = Hash.new(0)
people = Hash.new { |h, k| h[k] = [] }

rows.each do |row|
  login = row["login"].downcase
  name = display_name(row["nama"])
  sis_id = (row["peran"] == "siswa") ? row["nisn"].rjust(10, "0") : nil
  pseudonym = root.pseudonyms.active.by_unique_id(login).first
  if pseudonym
    user = pseudonym.user
    user.update!(name:, short_name: name, sortable_name: name) unless user.name == name && user.sortable_name == name
    pseudonym.update!(sis_user_id: sis_id) if sis_id && pseudonym.sis_user_id != sis_id
  else
    # sortable_name as written: Canvas would otherwise sort by the last word,
    # which is not a surname in most Indonesian names.
    user = User.create!(name:, short_name: name, sortable_name: name)
    user.pseudonyms.create!(account: root, unique_id: login, sis_user_id: sis_id,
                            password: row["kata_sandi"], password_confirmation: row["kata_sandi"])
    created[row["peran"]] += 1
  end
  user.register! unless user.registered?
  people[row["peran"]] << user
end

people["admin"].each do |admin|
  root.account_users.create!(user: admin) unless root.account_users.active.where(user: admin).exists?
end

course = root.courses.not_deleted.find_by(course_code: COURSE_CODE)
fresh = course.nil?
if fresh
  course = Course.create!(account: root, name: COURSE_NAME, course_code: COURSE_CODE, workflow_state: "claimed")
  migration = course.content_migrations.order(:id).last
  if migration
    deadline = Time.zone.now + 180
    sleep 3 until migration.reload.workflow_state.in?(%w[imported failed]) || Time.zone.now > deadline
    abort "penyalinan template belum selesai: #{migration.workflow_state}" unless migration.workflow_state == "imported"
  end
  course.reload
end
course.offer! unless course.available?

people["guru"].each do |teacher|
  course.enroll_teacher(teacher, enrollment_state: "active") unless course.teacher_enrollments.where(user: teacher).exists?
end
people["siswa"].each do |student|
  course.enroll_student(student, enrollment_state: "active") unless course.student_enrollments.where(user: student).exists?
end

def group(course, name)
  course.assignment_groups.active.find_by(name:) || course.assignment_groups.active.first
end

def add_to_module(course, module_name, item)
  # The module item takes the published state of the item itself.
  course.context_modules.active.find_by(name: module_name)&.add_item({ type: item.class.name.demodulize.underscore, id: item.id })
end

if fresh
  # Due dates at 23:59 school time, not 23:59 UTC.
  Time.zone = root.default_time_zone
  now = Time.zone.now
  due = ->(days) { (now + days.days).change(hour: 23, min: 59) }
  author = people["guru"].first || people["admin"].first

  course.announcements.create!(
    title: "Selamat datang di uji coba LMS",
    message: "<p>Mapel ini dipakai untuk mencoba LMS sekolah. Silakan kerjakan tugas, kuis, dan diskusi di " \
             "dalamnya. Bila bingung dengan sebuah istilah, klik ikon <strong>?</strong> atau buka menu " \
             "<strong>Bantuan</strong> lalu <strong>Panduan &amp; Kamus Istilah</strong>.</p>",
    user: author,
    workflow_state: "active"
  )

  intro = course.assignments.create!(
    title: "Tugas 1: Perkenalan Diri",
    description: "<p>Tuliskan nama panggilan, hobi, dan cita-citamu dalam 3–5 kalimat. " \
                 "Kamu boleh menulis langsung di kotak teks atau mengunggah berkas.</p>",
    points_possible: 100,
    grading_type: "points",
    submission_types: "online_text_entry,online_upload",
    due_at: due.call(7),
    assignment_group: group(course, "Asesmen Formatif"),
    workflow_state: "published"
  )
  add_to_module(course, "Asesmen Formatif", intro)

  upload = course.assignments.create!(
    title: "Tugas 2: Unggah Hasil Praktik",
    description: "<p>Unggah foto atau dokumen hasil kegiatan praktik minggu ini. " \
                 "Guru menilai dengan rubrik yang tampil di bawah tugas ini.</p>",
    points_possible: 100,
    grading_type: "points",
    submission_types: "online_upload",
    due_at: due.call(14),
    assignment_group: group(course, "Praktik dan Projek"),
    workflow_state: "published"
  )
  # Shown to students and filled in by the teacher in SpeedGrader; the score
  # itself stays out of 100, as Kurikulum Merdeka reports it.
  course.rubrics.first&.associate_with(upload, course, purpose: "grading", use_for_grading: false,
                                                       skip_updating_points_possible: true)
  add_to_module(course, "Praktik dan Projek", upload)

  quiz = course.quizzes.create!(
    title: "Kuis: Mengenal LMS",
    description: "<p>Lima soal pilihan ganda tentang cara memakai LMS ini. " \
                 "Boleh dikerjakan dua kali; nilai tertinggi yang dipakai.</p>",
    quiz_type: "assignment",
    assignment_group_id: group(course, "Asesmen Formatif").id,
    due_at: due.call(10),
    allowed_attempts: 2,
    scoring_policy: "keep_highest",
    shuffle_answers: true
  )
  [
    ["Mapel yang kamu ikuti tampil sebagai kartu di halaman ...", "Dasbor", ["Kalender", "Kotak Masuk", "Bantuan"]],
    ["Nilai yang sudah diberikan guru dapat dilihat di menu ...", "Nilai", ["Diskusi", "Pengumuman", "Kalender"]],
    ["Pesan pribadi kepada guru dikirim melalui ...", "Kotak Masuk", ["Pengumuman", "Silabus", "Modul"]],
    ["Bila bingung dengan sebuah istilah, kamu dapat menekan ikon ...", "Tanda tanya (?)",
     ["Tanda silang (×)", "Tanda tambah (+)", "Tiga garis (≡)"]],
    ["Tombol yang ditekan untuk mulai mengerjakan tugas adalah ...", "Mulai Tugas",
     ["Lihat Nilai", "Batal", "Perkecil Semua"]]
  ].each_with_index do |(text, right, wrong), i|
    answers = [{ text: right, weight: 100 }] + wrong.map { |w| { text: w, weight: 0 } }
    quiz.quiz_questions.create!(question_data: {
                                  question_name: "Soal #{i + 1}",
                                  question_type: "multiple_choice_question",
                                  question_text: "<p>#{text}</p>",
                                  points_possible: 20,
                                  answers:
                                })
  end
  quiz.generate_quiz_data
  quiz.published_at = now
  quiz.publish!
  add_to_module(course, "Asesmen Formatif", quiz)

  topic = course.discussion_topics.create!(
    title: "Diskusi: Harapanmu Belajar dengan LMS",
    message: "<p>Apa yang kamu harapkan dari belajar dengan LMS ini? Bagian mana yang masih membingungkan? " \
             "Tulis pendapatmu, lalu balas pendapat minimal satu temanmu.</p>",
    user: author,
    workflow_state: "active"
  )
  add_to_module(course, "Materi Pembelajaran", topic)
end

puts "akun baru: #{created.map { |role, n| "#{n} #{role}" }.join(", ").presence || "tidak ada"}"
puts "jumlah akun di berkas: #{people.map { |role, users| "#{users.size} #{role}" }.join(", ")}"
puts "mapel: #{course.name} (#{"#{HostUrl.protocol}://#{HostUrl.default_host}"}/courses/#{course.id}), " \
     "#{course.teacher_enrollments.active.count} guru, #{course.student_enrollments.active.count} siswa"
puts "kata sandi ada di deploy/data/kredensial-akun.md"
