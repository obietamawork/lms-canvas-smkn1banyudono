# frozen_string_literal: true

require "csv"
require "/seed/check"

COURSE_CODE = "UJI-LMS"

# seed.sh passes deploy/data/akun.csv on stdin.
text = $stdin.read.force_encoding(Encoding::UTF_8).delete_prefix("﻿")
if text.strip.empty?
  Check.that("berkas data/akun.csv ada", false)
  Check.finish
end
first = text.lines.first.to_s
rows = CSV.parse(text, headers: true, col_sep: (first.count(";") > first.count(",")) ? ";" : ",").map do |r|
  r.to_h.transform_values { |v| v.to_s.strip }
end

root = Account.default
course = root.courses.not_deleted.find_by(course_code: COURSE_CODE)
Check.that("mapel uji coba ada dan terbit", course&.available?, course&.workflow_state)
Check.that("mapel uji coba berisi kerangka template umum",
           course && course.context_modules.active.count >= 6 &&
           course.assignment_groups.active.pluck(:name).include?("Praktik dan Projek"))
Check.that("mapel uji coba berisi tugas, kuis, dan diskusi",
           course && course.assignments.published.count >= 3 && course.discussion_topics.only_discussion_topics.active.exists?)

missing = []
wrong_role = []
original_password = 0
rows.each do |row|
  pseudonym = root.pseudonyms.active.by_unique_id(row["login"].downcase).first
  unless pseudonym
    missing << row["login"]
    next
  end
  user = pseudonym.user
  original_password += 1 if pseudonym.valid_password?(row["kata_sandi"])
  ok = case row["peran"]
       when "admin" then root.account_users.active.where(user:).exists?
       when "guru" then course&.teacher_enrollments&.active&.where(user:)&.exists?
       when "siswa"
         course&.student_enrollments&.active&.where(user:)&.exists? &&
         pseudonym.sis_user_id == row["nisn"].rjust(10, "0")
       end
  wrong_role << row["login"] unless ok
end

Check.that("semua #{rows.size} akun di berkas ada", missing.empty?, missing)
Check.that("admin menjadi admin sekolah, guru mengajar dan siswa terdaftar di mapel uji coba (NISN sebagai ID Data Sekolah)",
           wrong_role.empty?, wrong_role)
# Informational: owners may already have changed their password.
puts "INFO  #{original_password} dari #{rows.size} akun masih memakai kata sandi dari berkas"

Check.finish
