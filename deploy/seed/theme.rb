# frozen_string_literal: true

# Applies the school theme: colours (Canvas theme variables), a login welcome
# message, and the custom CSS/JS shipped in the image under /custom. The
# Canvas logo is intentionally not overridden. Safe to run repeatedly; the CSS
# and JS URLs carry a content hash, so changing a file and re-running makes
# browsers fetch the new version.

require "digest"

root = Account.default

css_hash = Digest::MD5.file("/usr/src/app/public/custom/smk-theme.css").hexdigest
js_hash = Digest::MD5.file("/usr/src/app/public/custom/smk-theme.js").hexdigest

variables = {
  "ic-brand-primary" => "#1F4E79",
  "ic-link-color" => "#1B5E9E",
  "ic-brand-font-color-dark" => "#1F2A37",
  "ic-brand-button--primary-bgd" => "#1F4E79",
  "ic-brand-button--primary-text" => "#ffffff",
  "ic-brand-button--secondary-bgd" => "#374151",
  "ic-brand-button--secondary-text" => "#ffffff",
  "ic-brand-global-nav-bgd" => "#14263D",
  "ic-brand-global-nav-logo-bgd" => "#0F1D30",
  "ic-brand-global-nav-ic-icon-svg-fill" => "#ffffff",
  "ic-brand-global-nav-ic-icon-svg-fill--active" => "#9CC9F5",
  "ic-brand-global-nav-menu-item__text-color" => "#ffffff",
  "ic-brand-global-nav-menu-item__text-color--active" => "#9CC9F5",
  "ic-brand-global-nav-menu-item__badge-bgd--active" => "#1F4E79",
  "ic-brand-Login-body-bgd-color" => "#14263D",
  "ic-brand-Login-body-bgd-shadow-color" => "#0F1D30"
}

config = BrandConfig.for(
  variables:,
  parent_md5: nil,
  css_overrides: "/custom/smk-theme.css?v=#{css_hash}",
  js_overrides: "/custom/smk-theme.js?v=#{js_hash}"
)
config.save_unless_dup!
config.save_all_files!

# Help menu in the left menu: the school's guide and glossary first. The
# Canvas Guides link stays, labelled as English, below it. The menu's own name
# is left to the translation ("Bantuan", see config/locales/id_smk.yml): a
# custom help_link_name would freeze it in one language.
everyone = %w[user student teacher admin observer unenrolled]
root.settings.delete(:help_link_name)
root.settings[:new_custom_help_links] = true
root.settings[:custom_help_links] = [
  {
    id: "smk_panduan",
    type: "custom",
    text: "Panduan & Kamus Istilah",
    subtext: "Arti istilah di LMS ini dan langkah dasar untuk guru, siswa, dan admin.",
    url: "/custom/panduan.html",
    available_to: everyone,
    is_featured: true,
    is_new: false,
    feature_headline: "Bingung dengan sebuah istilah? Mulai dari sini."
  },
  {
    id: "search_the_canvas_guides",
    type: "default",
    text: "Panduan resmi Canvas (bahasa Inggris)",
    available_to: everyone,
    is_featured: false,
    is_new: false
  }
]

old_md5 = root.brand_config_md5
root.settings[:global_includes] = true
root.brand_config_md5 = config.md5
root.save!
BrandConfig.destroy_if_unused(old_md5) if old_md5 && old_md5 != config.md5

puts "theme applied: brand config #{config.md5}"
