# frozen_string_literal: true

TEMPLATE_ROOT = File.expand_path(__dir__)

def detect_database_gem
  return "sqlite3" unless File.exist?("Gemfile")

  content = File.read("Gemfile")
  %w[sqlite3 pg postgresql mysql2 trilogy].each do |database_gem|
    return database_gem if content.match?(%r{^\s*gem\s+"#{Regexp.escape(database_gem)}"})
  end

  "sqlite3"
end

def write_normalized_gemfile(database_gem)
  root_gems = [
    "awesome_print",
    "bootsnap",
    "image_processing",
    "importmap-rails",
    "kamal",
    "propshaft",
    "puma",
    "rails",
    "solid_cable",
    "solid_cache",
    "solid_queue",
    database_gem,
    "stimulus-rails",
    "tailwindcss-rails",
    "thruster",
    "turbo-rails",
    "tzinfo-data",
  ].select(&:itself)

  lines = []
  lines << 'source "https://rubygems.org"'
  lines << ""

  root_gems.each do |gem_name|
    lines << %(gem "#{gem_name}")
  end

  lines << ""
  lines << "group :development, :test do"
    %w[
      rspec-rails
      brakeman
      bundler-audit
      debug
    flay
    flog
    reek
    rubocop
    rubocop-erb
    rubocop-rails
    rubycritic
  ].sort.each { |gem_name| lines << %(  gem "#{gem_name}") }
  lines << "end"

  lines << ""
  lines << "group :development do"
  %w[
    hotwire-livereload
    ruby-lsp
    web-console
  ].sort.each { |gem_name| lines << %(  gem "#{gem_name}") }
  lines << "end"

  lines << ""
  lines << "group :test do"
  %w[
    capybara
    selenium-webdriver
  ].sort.each { |gem_name| lines << %(  gem "#{gem_name}") }
  lines << "end"

  File.write("Gemfile", lines.join("\n") + "\n")
end

def ensure_executable(file_path)
  return unless File.exist?(file_path)

  mode = File.stat(file_path).mode
  FileUtils.chmod(mode | 0o111, file_path)
end

def replace_or_copy(file_path, content)
  File.write(file_path, content)
end

def module_name_from_application
  content = File.read("config/application.rb")
  content.match(%r{\bmodule\s+([A-Za-z]\w*)})&.[](1) || "Application"
end

def write_application_config(module_name)
  replace_or_copy(
    "config/application.rb",
    <<~RUBY,
      require_relative "boot"

      require "rails/all"

      Bundler.require(*Rails.groups)

      module #{module_name}
        class Application < Rails::Application
          config.load_defaults 8.1

          config.autoload_lib(ignore: %w[assets tasks rubocop])

          config.autoload_paths << Rails.root.join("app/domain")
          config.autoload_paths << Rails.root.join("app/adapters")
          config.autoload_paths << Rails.root.join("app/systems")
          config.eager_load_paths << Rails.root.join("app/domain")
          config.eager_load_paths << Rails.root.join("app/adapters")
          config.eager_load_paths << Rails.root.join("app/systems")

          config.generators do |g|
            g.test_framework :rspec
          end
        end
      end
    RUBY
  )
end

def write_layout_file(module_name)
  replace_or_copy(
    "app/views/layouts/application.html.erb",
    <<~ERB,
      <!DOCTYPE html>
      <html>
        <head>
          <title><%= content_for(:title) || "#{module_name}" %></title>
          <meta name="viewport" content="width=device-width,initial-scale=1">
          <meta name="apple-mobile-web-app-capable" content="yes">
          <meta name="application-name" content="#{module_name}">
          <meta name="mobile-web-app-capable" content="yes">
          <%= csrf_meta_tags %>
          <%= csp_meta_tag %>

          <%= stylesheet_link_tag :app, "data-turbo-track": Rails.env.production? ? "reload" : "" %>
          <%= javascript_importmap_tags %>
        </head>

        <body>
          <main class="container mx-auto mt-28 px-5 flex">
            <%= yield %>
          </main>
        </body>
      </html>
  ERB
  )
end

def write_landing_page(module_name)
  empty_directory "app/controllers"
  empty_directory "app/views/home"

  replace_or_copy(
    "app/controllers/home_controller.rb",
    <<~RUBY,
      class HomeController < ApplicationController
        def index
        end
      end
    RUBY
  )

  replace_or_copy(
    "app/views/home/index.html.erb",
    <<~ERB,
      <section class="space-y-4">
        <h1 class="text-3xl font-bold"><%= content_for?(:title) ? content_for(:title) : "#{module_name}" %></h1>
        <p class="text-gray-700">Your generated app is ready.</p>
      </section>
    ERB
  )
end

def write_root_route
  routes = File.read("config/routes.rb")

  return if routes.match?(%r{^\s*root\s+"home#index"}m)

  if routes.match?(%r{^\s*#\s*root\s+"[^"]+"}m)
    gsub_file("config/routes.rb", %r{^\s*#\s*root\s+"[^"]+"$}, '  root "home#index"')
    return
  end

  if routes.match?(%r{^\s*root\s+"[^"]+"}m)
    gsub_file("config/routes.rb", %r{^\s*root\s+"[^"]+"$}, '  root "home#index"')
    return
  end

  insert_into_file("config/routes.rb", "  root \"home#index\"\n", before: /end\s*$/)
end

def write_ci_config
  replace_or_copy(
    "config/ci.rb",
    <<~RUBY,
      # Run using bin/ci

      CI.run do
        step "Setup", "bin/setup --skip-server"

        step "Style: Ruby", "bin/rubocop"

        step "Security: Gem audit", "bin/bundler-audit"
        step "Security: Importmap vulnerability audit", "bin/importmap audit"
        step "Security: Brakeman code analysis", "bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error"
        step "Tests: Rails", "bin/rspec"
        step "Tests: Seeds", "env RAILS_ENV=test bin/rails db:seed:replant"
      end
    RUBY
  )
end

def write_development_hosts
  return if File.read("config/environments/development.rb").include?(%{config.hosts << "lvh.me"})

  inject_into_file(
    "config/environments/development.rb",
    "  config.hosts << \"lvh.me\"\n",
    after: "Rails.application.configure do\n"
  )
end

def install_importmap_stack
  importmap_missing = !File.exist?("config/importmap.rb") || !File.exist?("app/javascript/application.js") || !File.exist?("app/javascript/controllers/application.js")
  return unless importmap_missing

  run "BUNDLE_GEMFILE= bundle exec rails importmap:install"
  run "BUNDLE_GEMFILE= bundle exec rails stimulus:install:importmap"
  run "BUNDLE_GEMFILE= bundle exec rails turbo:install:importmap"

  if File.exist?("bin/importmap")
    remove_file "bin/importmap"
  end
  copy_file File.join(TEMPLATE_ROOT, "importmap/bin/importmap"), "bin/importmap"

  ensure_executable("bin/importmap")
end

def install_solid_components
  return if File.exist?("config/queue.yml") && File.exist?("config/cache.yml") && File.exist?("config/cable.yml")

  run "BUNDLE_GEMFILE= bundle exec rails generate solid_cache:install" if !File.exist?("config/cache.yml")
  run "BUNDLE_GEMFILE= bundle exec rails generate solid_queue:install" if !File.exist?("config/queue.yml")
  run "BUNDLE_GEMFILE= bundle exec rails generate solid_cable:install" if !File.exist?("config/cable.yml")
end

def install_tailwind_stack
  app_tailwind_input = File.exist?("app/assets/tailwind/application.css")
  app_tailwind_output = File.exist?("app/assets/builds/tailwind.css")
  return if app_tailwind_input && app_tailwind_output

  run "BUNDLE_GEMFILE= bundle exec rails tailwindcss:install"

  remove_file "bin/dev" if File.exist?("bin/dev")
  remove_file "Procfile.dev" if File.exist?("Procfile.dev")

  write_tailwind_puma_plugin
end

def write_tailwind_puma_plugin
  content = File.read("config/puma.rb")
  return if content.include?("plugin :tailwindcss")

  inject_into_file(
    "config/puma.rb",
    "plugin :tailwindcss if ENV.fetch(\"RAILS_ENV\", \"development\") == \"development\"\n",
    after: "plugin :tmp_restart\n"
  )
end

def copy_quality_assets
  copy_file File.join(TEMPLATE_ROOT, "Makefile"), "Makefile"
  copy_file File.join(TEMPLATE_ROOT, "rubocop/.rubocop.yml"), ".rubocop.yml"
  copy_file File.join(TEMPLATE_ROOT, "rubocop/bin/rubocop"), "bin/rubocop"
  directory File.join(TEMPLATE_ROOT, "rubocop/lib"), "lib"

  copy_file File.join(TEMPLATE_ROOT, "rspec/.rspec"), ".rspec"
  copy_file File.join(TEMPLATE_ROOT, "rspec/bin/rspec"), "bin/rspec"
  copy_file File.join(TEMPLATE_ROOT, "rspec/spec/spec_helper.rb"), "spec/spec_helper.rb"
  copy_file File.join(TEMPLATE_ROOT, "rspec/spec/rails_helper.rb"), "spec/rails_helper.rb"

  copy_file File.join(TEMPLATE_ROOT, ".reek.yml"), ".reek.yml"
  copy_file File.join(TEMPLATE_ROOT, ".rubycritic.yml"), ".rubycritic.yml"
  copy_file File.join(TEMPLATE_ROOT, ".flayignore"), ".flayignore"

  copy_file File.join(TEMPLATE_ROOT, "bin/bundler-audit"), "bin/bundler-audit"
  copy_file File.join(TEMPLATE_ROOT, "bin/brakeman"), "bin/brakeman"
  copy_file File.join(TEMPLATE_ROOT, "bin/ci"), "bin/ci"

  copy_file File.join(TEMPLATE_ROOT, "spec/requests/base_template_architecture_spec.rb"), "spec/requests/base_template_architecture_spec.rb"

  ensure_executable("bin/rubocop")
  ensure_executable("bin/rspec")
  ensure_executable("bin/bundler-audit")
  ensure_executable("bin/brakeman")
  ensure_executable("bin/ci")
end

def clear_lockfile
  File.write("Gemfile.lock", "")
end

def ensure_initial_git_commit
  unless File.directory?(".git")
    run "git init"
  end

  if system("git", "rev-parse", "--verify", "HEAD", out: File::NULL, err: File::NULL)
    return
  end

  run "git add --all"

  commit_exit_code = system("git", "commit", "-m", "Initial commit", out: File::NULL, err: File::NULL)

  return if commit_exit_code

  raise "Unable to create initial commit. Ensure Git user.name and user.email are configured."
end

empty_directory "app/domain"
empty_directory "app/adapters"
empty_directory "app/systems"
empty_directory "spec/domain"
empty_directory "spec/requests"
empty_directory "spec/support"

database_gem = detect_database_gem
write_normalized_gemfile(database_gem)

run "BUNDLE_GEMFILE= bundle install --quiet"

write_application_config(module_name_from_application)
write_layout_file(module_name_from_application)
write_landing_page(module_name_from_application)
write_root_route
write_ci_config
write_development_hosts

install_importmap_stack
install_solid_components
install_tailwind_stack

copy_quality_assets

clear_lockfile

after_bundle do
  clear_lockfile
  ensure_initial_git_commit
end
