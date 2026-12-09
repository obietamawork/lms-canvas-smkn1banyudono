# frozen_string_literal: true

# Removes everything seed/loadtest.rb created.

Pseudonym.active.where("unique_id ~ '^uji[0-9]{2}$'").find_each do |pseudonym|
  user = pseudonym.user
  user.destroy if user.name.start_with?("Siswa Uji ")
end
Course.where(course_code: "ZZ-BEBAN").not_deleted.find_each(&:destroy)

puts "loadtest data removed; remaining test users: #{Pseudonym.active.where("unique_id ~ '^uji[0-9]{2}$'").count}"
