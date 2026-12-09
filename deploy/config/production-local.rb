# frozen_string_literal: true

# config/environments/production.rb evaluates this file inside its configure
# block. CANVAS_SSL=false lets the site run over plain http (a local test, or
# a LAN with no certificate); login cookies are then no longer https-only.
config.force_ssl = ENV.fetch("CANVAS_SSL", "true") != "false"
