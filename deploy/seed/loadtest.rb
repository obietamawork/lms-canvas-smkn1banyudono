# frozen_string_literal: true

# Creates 40 synthetic students (uji01..uji40) enrolled in one throwaway course
# inside the TKJ sub-account, so the load test sees a course that was built
# from the template, like a real one. Remove everything with
# `bash seed.sh loadtest_cleanup apply`. Safe to run repeatedly.

COUNT = 40
PASSWORD = "BebanUji-2026"

root = Account.default
tkj = root.sub_accounts.find_by!(name: "Teknik Komputer dan Jaringan")

course = tkj.courses.not_deleted.find_by(name: "ZZ-BEBAN Uji Beban") ||
         Course.create!(account: tkj, name: "ZZ-BEBAN Uji Beban", course_code: "ZZ-BEBAN", workflow_state: "claimed")

migration = course.content_migrations.order(:id).last
if migration
  deadline = Time.zone.now + 180
  sleep 3 until migration.reload.workflow_state.in?(%w[imported failed]) || Time.zone.now > deadline
  abort "template copy did not finish: #{migration.workflow_state}" unless migration.workflow_state == "imported"
end

course.offer! unless course.available?

COUNT.times do |i|
  login = format("uji%02d", i + 1)
  pseudonym = Pseudonym.active.by_unique_id(login).first
  user = pseudonym&.user || User.create!(name: "Siswa Uji #{format("%02d", i + 1)}")
  unless pseudonym
    user.pseudonyms.create!(account: root, unique_id: login, password: PASSWORD, password_confirmation: PASSWORD)
  end
  course.enroll_student(user, enrollment_state: "active") unless course.student_enrollments.where(user:).exists?
end

puts "course_id=#{course.id} students=#{course.student_enrollments.active.count} password=#{PASSWORD}"
