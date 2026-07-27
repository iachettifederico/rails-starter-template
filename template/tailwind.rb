# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

def write_tailwind_puma_plugin
  content = File.read("config/puma.rb")
  return if content.include?("plugin :tailwindcss")

  inject_into_file(
    "config/puma.rb",
    "plugin :tailwindcss if ENV.fetch(\"RAILS_ENV\", \"development\") == \"development\"\n",
    after: "plugin :tmp_restart\n"
  )
end

def install_tailwind_stack
  app_tailwind_input = File.exist?("app/assets/tailwind/application.css")
  app_tailwind_output = File.exist?("app/assets/builds/tailwind.css")

  unless app_tailwind_input && app_tailwind_output
    run "BUNDLE_GEMFILE= bundle exec rails tailwindcss:install"

    remove_file "bin/dev" if File.exist?("bin/dev")
    remove_file "Procfile.dev" if File.exist?("Procfile.dev")
  end

  write_tailwind_puma_plugin
end

add_gem_unless_declared "tailwindcss-rails"
run "BUNDLE_GEMFILE= bundle install --quiet"

install_tailwind_stack
schedule_rubocop_autocorrect
