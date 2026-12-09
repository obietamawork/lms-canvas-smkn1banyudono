# frozen_string_literal: true

require "/seed/check"

root = Account.default.reload

Check.that("account name is SMK Negeri 1 Banyudono", root.name == "SMK Negeri 1 Banyudono", root.name)
Check.that("default language is Indonesian", root.default_locale == "id", root.default_locale)
Check.that("default time zone is Jakarta (WIB)", root.default_time_zone.tzinfo.name == "Asia/Jakarta", root.default_time_zone.tzinfo.name)
Check.that("self registration is closed", !root.self_registration? && !root.open_registration?)
Check.that("login field is labelled Email atau NIS", root.login_handle_name == "Email atau NIS", root.login_handle_name)
Check.that("login page renders in Indonesian",
           I18n.with_locale(:id) { I18n.t("Login", default: "Login") } .present?)
Check.that("user interface language Indonesian is available",
           I18n.available_locales.include?(:id), I18n.available_locales.first(5))

Check.finish
