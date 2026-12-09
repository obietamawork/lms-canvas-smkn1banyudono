# frozen_string_literal: true

# School identity and regional defaults. Safe to run repeatedly.

root = Account.default

root.name = "SMK Negeri 1 Banyudono"
root.default_locale = "id"
root.default_time_zone = "Asia/Jakarta"
root.settings[:open_registration] = false
root.settings[:login_handle_name] = "Email atau NIS"
root.save!

puts "identity applied: #{root.name} / #{root.default_locale} / #{root.default_time_zone.tzinfo.name}"
