# frozen_string_literal: true

require "/seed/check"

root = Account.default.reload
brand = root.brand_config

Check.that("CSS/JS akun diizinkan", root.global_includes?)
Check.that("akun memakai brand config", !brand.nil?)
if brand
  vars = brand.variables || {}
  Check.that("warna utama biru tua", vars["ic-brand-primary"] == "#1F4E79", vars["ic-brand-primary"])
  Check.that("navigasi global biru gelap", vars["ic-brand-global-nav-bgd"] == "#14263D", vars["ic-brand-global-nav-bgd"])
  Check.that("logo Canvas tidak diganti",
             !vars.key?("ic-brand-header-image") && !vars.key?("ic-brand-Login-logo"), vars.keys)
  Check.that("CSS tema terhubung dan berversi", brand.css_overrides.to_s.match?(%r{\A/custom/smk-theme\.css\?v=\h{32}\z}), brand.css_overrides)
  Check.that("JS tema terhubung dan berversi", brand.js_overrides.to_s.match?(%r{\A/custom/smk-theme\.js\?v=\h{32}\z}), brand.js_overrides)
  Check.that("berkas variabel tema tertulis (json, js, css)",
             %i[json_file js_file css_file].all? { |f| brand.public_send(f).exist? })
end
Check.that("berkas CSS tema ada di image", File.exist?("/usr/src/app/public/custom/smk-theme.css"))
Check.that("berkas JS tema ada di image", File.exist?("/usr/src/app/public/custom/smk-theme.js"))

js = File.read("/usr/src/app/public/custom/smk-theme.js")
Check.that("JS tema memuat sambutan login dan nama sekolah",
           js.include?("Selamat datang di LMS") && js.include?("SMK Negeri 1 Banyudono"))
Check.that("JS tema memuat kamus istilah untuk ikon ?",
           js.include?("id-data-sekolah") && js.include?("window.SMK_LMS"))
Check.that("halaman panduan ada di image", File.exist?("/usr/src/app/public/custom/panduan.html"))

links = root.help_links
Check.that("nama menu bantuan mengikuti terjemahan", root.settings[:help_link_name].nil?, root.settings[:help_link_name])
Check.that("menu bantuan bernama Bantuan", I18n.backend.send(:lookup, :id, "help_4c4968b1") == "Bantuan",
           I18n.backend.send(:lookup, :id, "help_4c4968b1"))
Check.that("tautan panduan sekolah tampil paling atas di menu bantuan",
           links.first && links.first[:url] == "/custom/panduan.html" && links.first[:is_featured],
           links.first)

# config/locales/id_smk.yml (made by deploy/i18n/istilah.py) overrides id.yml.
sis_label = I18n.backend.send(:lookup, :id, "sis_id_4495a887")
Check.that("istilah sekolah dimuat (ID SIS menjadi ID Data Sekolah)", sis_label == "ID Data Sekolah", sis_label)
# Guards against the renaming touching settings inside the locale files:
# "default" -> "bawaan" once broke every page that shows a decimal number.
rounded = begin
  ActiveSupport::NumberHelper.number_to_rounded(12.345, precision: 2, locale: :id)
rescue => e
  e.message
end
Check.that("angka berpecahan tampil normal dalam bahasa Indonesia", rounded.to_s.match?(/\A12[.,]3[45]\z/), rounded)
Check.that("terjemahan JS memuat istilah sekolah",
           Dir["/usr/src/app/public/dist/javascripts/translations/id-*.json"].any? do |f|
             File.read(f).include?("ID Data Sekolah")
           end)

Check.finish
