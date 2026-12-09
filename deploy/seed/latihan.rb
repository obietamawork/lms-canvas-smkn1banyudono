# frozen_string_literal: true

# Practice accounts and one practice course, so the school can try the LMS
# before real use: an admin, a teacher and three students (logins latihan.*),
# enrolled in "Latihan - Komputer dan Jaringan Dasar" in the TKJ sub-account,
# which is filled from the TKJ template plus a few sample activities.
#
# Every run sets new random passwords and prints them. Course content is only
# added when the course is first created, so practice work is never reset.
# Remove everything with `bash seed.sh latihan_cleanup apply`.

require "securerandom"

COURSE_CODE = "LATIHAN-TKJ"
COURSE_NAME = "Latihan - Komputer dan Jaringan Dasar"

ACCOUNTS = [
  { login: "latihan.admin", name: "Admin Latihan", role: :admin },
  { login: "latihan.guru", name: "Guru Latihan", role: :teacher },
  { login: "latihan.siswa1", name: "Siswa Latihan 1", role: :student },
  { login: "latihan.siswa2", name: "Siswa Latihan 2", role: :student },
  { login: "latihan.siswa3", name: "Siswa Latihan 3", role: :student }
].freeze

root = Account.default
tkj = root.sub_accounts.find_by!(name: "Teknik Komputer dan Jaringan")

# 12 random characters (about 58 bits), in groups so they are easy to type;
# letters and digits that look alike (0/o, 1/l/i) are left out.
PASSWORD_CHARS = "abcdefghjkmnpqrstuvwxyz23456789".chars.freeze

def new_password
  Array.new(3) { Array.new(4) { PASSWORD_CHARS[SecureRandom.random_number(PASSWORD_CHARS.size)] }.join }.join("-")
end

credentials = []
users = {}
ACCOUNTS.each do |spec|
  password = new_password
  pseudonym = Pseudonym.active.by_unique_id(spec[:login]).first
  if pseudonym
    pseudonym.password = password
    pseudonym.password_confirmation = password
    pseudonym.save!
  else
    user = User.create!(name: spec[:name])
    pseudonym = user.pseudonyms.create!(account: root, unique_id: spec[:login],
                                        password:, password_confirmation: password)
  end
  user = pseudonym.user
  user.register! unless user.registered?
  users[spec[:login]] = user
  credentials << [spec, password]
end

admin = users["latihan.admin"]
root.account_users.create!(user: admin) unless root.account_users.active.where(user: admin).exists?

teacher = users["latihan.guru"]
students = ACCOUNTS.select { |s| s[:role] == :student }.map { |s| users[s[:login]] }

course = tkj.courses.not_deleted.find_by(course_code: COURSE_CODE)
fresh = course.nil?
if fresh
  course = Course.create!(account: tkj, name: COURSE_NAME, course_code: COURSE_CODE, workflow_state: "claimed")
  migration = course.content_migrations.order(:id).last
  if migration
    deadline = Time.zone.now + 180
    sleep 3 until migration.reload.workflow_state.in?(%w[imported failed]) || Time.zone.now > deadline
    abort "template copy did not finish: #{migration.workflow_state}" unless migration.workflow_state == "imported"
  end
  course.reload
end
course.offer! unless course.available?

course.enroll_teacher(teacher, enrollment_state: "active") unless course.teacher_enrollments.where(user: teacher).exists?
students.each do |student|
  course.enroll_student(student, enrollment_state: "active") unless course.student_enrollments.where(user: student).exists?
end

def group(course, name)
  course.assignment_groups.active.find_by(name:) || course.assignment_groups.active.first
end

def add_to_module(course, module_name, item)
  mod = course.context_modules.active.find_by(name: module_name)
  return unless mod

  # The module item takes the published state of the item itself.
  mod.add_item({ type: item.class.name.demodulize.underscore, id: item.id })
end

# Due dates at 23:59 school time, not 23:59 UTC (06:59 the next morning in WIB).
Time.zone = root.default_time_zone

if fresh
  now = Time.zone.now
  due = ->(days) { (now + days.days).change(hour: 23, min: 59) }

  course.announcements.create!(
    title: "Selamat datang di mapel latihan",
    message: "<p>Mapel ini hanya untuk berlatih. Silakan coba mengumpulkan tugas, mengerjakan kuis, " \
             "dan membalas diskusi. Bila bingung dengan sebuah istilah, klik ikon <strong>?</strong> " \
             "atau buka menu <strong>Bantuan</strong> lalu <strong>Panduan &amp; Kamus Istilah</strong>.</p>",
    user: teacher,
    workflow_state: "active"
  )

  task = course.assignments.create!(
    title: "Tugas 1: Mengenal Perangkat Jaringan",
    description: "<p>Sebutkan lima perangkat jaringan (misalnya router, switch, access point) " \
                 "beserta fungsinya masing-masing. Tulis jawaban langsung di kotak teks atau unggah berkas.</p>",
    points_possible: 100,
    grading_type: "points",
    submission_types: "online_text_entry,online_upload",
    due_at: due.call(7),
    assignment_group: group(course, "Asesmen Formatif"),
    workflow_state: "published"
  )
  add_to_module(course, "Asesmen Formatif", task)

  practice = course.assignments.create!(
    title: "Praktik: Membuat Kabel UTP Straight",
    description: "<p>Buat satu kabel UTP <em>straight</em> sesuai standar T568B, uji dengan LAN tester, " \
                 "lalu unggah foto hasil kabel dan hasil pengujiannya.</p>",
    points_possible: 100,
    grading_type: "points",
    submission_types: "online_upload",
    due_at: due.call(14),
    assignment_group: group(course, "Praktik Laboratorium"),
    workflow_state: "published"
  )
  # Shown to students and filled in by the teacher in SpeedGrader; the score
  # itself stays out of 100, as Kurikulum Merdeka reports it.
  rubric = course.rubrics.first
  rubric&.associate_with(practice, course, purpose: "grading", use_for_grading: false,
                                           skip_updating_points_possible: true)
  add_to_module(course, "Praktik Laboratorium Jaringan", practice)

  quiz = course.quizzes.create!(
    title: "Kuis 1: Dasar Jaringan Komputer",
    description: "<p>Lima soal pilihan ganda. Boleh dikerjakan dua kali; nilai tertinggi yang dipakai.</p>",
    quiz_type: "assignment",
    assignment_group_id: group(course, "Asesmen Formatif").id,
    due_at: due.call(10),
    allowed_attempts: 2,
    scoring_policy: "keep_highest",
    shuffle_answers: true
  )
  [
    ["Perangkat yang menghubungkan dua jaringan yang berbeda disebut ...", "Router", ["Switch", "Hub", "Repeater"]],
    ["Standar urutan warna kabel UTP yang umum dipakai di Indonesia adalah ...", "T568B", ["T568C", "RJ-11", "IEEE 802.11"]],
    ["Alamat IP versi 4 terdiri dari ... bit.", "32", ["16", "64", "128"]],
    ["Topologi yang semua perangkatnya terhubung ke satu titik pusat adalah ...", "Star", ["Bus", "Ring", "Mesh"]],
    ["Perintah untuk menguji apakah komputer lain dapat dihubungi adalah ...", "ping", ["ipconfig", "netstat", "hostname"]]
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
    title: "Diskusi: Internet di Rumahmu",
    message: "<p>Ceritakan jenis koneksi internet di rumahmu (kabel, WiFi, atau data seluler) " \
             "dan kendala yang pernah kamu alami. Balas juga cerita temanmu.</p>",
    user: teacher,
    workflow_state: "active"
  )
  add_to_module(course, "Materi Pembelajaran", topic)

  # Work from the other two students, so the teacher has something to grade
  # and the student account used for practice (siswa1) still has everything to do.
  task.submit_homework(students[1], submission_type: "online_text_entry",
                                    body: "<p>Router, switch, access point, modem, dan kabel UTP.</p>")
  task.submit_homework(students[2], submission_type: "online_text_entry",
                                    body: "<p>1. Router: menghubungkan jaringan. 2. Switch: membagi koneksi ke banyak komputer.</p>")
  task.grade_student(students[1], grade: "80", grader: teacher)
  topic.reply_from(user: students[1], text: "Di rumah saya pakai WiFi dari IndiHome, kadang lambat saat malam.")
end

puts
puts "Mapel latihan: #{course.name} (id #{course.id})"
puts "Alamat: #{HostUrl.protocol}://#{HostUrl.default_host}/courses/#{course.id}"
puts
credentials.each do |spec, password|
  puts format("  %-8s %-16s %-17s %s", spec[:role], spec[:login], password, spec[:name])
end
