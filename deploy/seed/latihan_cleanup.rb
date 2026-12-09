# frozen_string_literal: true

# Removes everything seed/latihan.rb created: the latihan.* accounts and the
# practice course (Canvas soft-deletes both).

root = Account.default
Pseudonym.active.where("unique_id LIKE 'latihan.%'").find_each do |pseudonym|
  user = pseudonym.user
  next unless user.name.end_with?("Latihan") || user.name.start_with?("Siswa Latihan ")

  root.account_users.active.where(user:).find_each(&:destroy)
  user.destroy
end
Course.where(course_code: "LATIHAN-TKJ").not_deleted.find_each(&:destroy)

puts "data latihan dihapus; akun latihan tersisa: #{Pseudonym.active.where("unique_id LIKE 'latihan.%'").count}, " \
     "mapel latihan tersisa: #{Course.where(course_code: "LATIHAN-TKJ").not_deleted.count}"
