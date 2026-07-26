# frozen_string_literal: true

RUBOCOP_TEMPLATE_DIR = File.join(__dir__, "rubocop")
RSPEC_TEMPLATE_DIR = File.join(__dir__, "rspec")
IMPORTMAP_TEMPLATE_DIR = File.join(__dir__, "importmap")

BASE_DIRS = %w[
  app/domain
  app/adapters
  app/systems
  spec/domain
  spec/requests
  spec/support
].freeze

source_ruby_version = File.join(File.expand_path("..", __dir__), ".ruby-version")
if File.exist?(source_ruby_version)
  create_file ".ruby-version", File.read(source_ruby_version).strip + "\n", force: true
end

def gem_present?(name)
  File.read("Gemfile").match?(%r{(^|\n)\s*gem\s+['"]#{Regexp.escape(name)}['"]})
end

def add_gem_if_missing(name, version = nil, **options)
  return if gem_present?(name)

  gem(name, version, **options)
end

BASE_DIRS.each do |path|
  empty_directory path
  create_file(File.join(path, ".keep"), "")
end

add_gem_if_missing("awesome_print")
add_gem_if_missing("rspec-rails", group: %i[development test])
add_gem_if_missing("bundler-audit", require: false, group: :development)
add_gem_if_missing("brakeman", require: false, group: :development)
add_gem_if_missing("rubocop", require: false, group: :development)
add_gem_if_missing("rubocop-erb", require: false, group: :development)
add_gem_if_missing("rubocop-rails", require: false, group: :development)
add_gem_if_missing("ruby-lsp", require: false, group: :development)
add_gem_if_missing("hotwire-livereload", group: :development)

def app_bundle_exec(command)
  run "BUNDLE_GEMFILE=#{File.expand_path("Gemfile")} bundle exec #{command}"
end

after_bundle do
  run "rm -rf test"

  unless File.exist?("config/importmap.rb")
    run "rm -f bin/importmap"
    app_bundle_exec "bin/rails importmap:install"
  end

  unless File.exist?("app/javascript/application.js")
    app_bundle_exec "bin/rails turbo:install"
  end

  unless Dir.exist?("app/javascript/controllers")
    app_bundle_exec "bin/rails stimulus:install"
  end

  app_bundle_exec "bin/rails generate rspec:install"

  template_rspec_dotfile = File.join(RSPEC_TEMPLATE_DIR, ".rspec")
  template_rspec_spec_helper = File.join(RSPEC_TEMPLATE_DIR, "spec", "spec_helper.rb")
  template_rspec_rails_helper = File.join(RSPEC_TEMPLATE_DIR, "spec", "rails_helper.rb")
  template_rspec_bin = File.join(RSPEC_TEMPLATE_DIR, "bin", "rspec")

  if File.exist?(template_rspec_dotfile)
    create_file ".rspec", File.read(template_rspec_dotfile), force: true
  end

  if File.exist?(template_rspec_spec_helper)
    create_file "spec/spec_helper.rb", File.read(template_rspec_spec_helper), force: true
  end

  if File.exist?(template_rspec_rails_helper)
    create_file "spec/rails_helper.rb", File.read(template_rspec_rails_helper), force: true
  end

  if File.exist?(template_rspec_bin)
    create_file "bin/rspec", File.read(template_rspec_bin), force: true
    run "chmod +x bin/rspec"
  end

  template_rubocop_config = File.join(RUBOCOP_TEMPLATE_DIR, ".rubocop.yml")
  template_rubocop_bin = File.join(RUBOCOP_TEMPLATE_DIR, "bin", "rubocop")
  domain_cop = File.join(RUBOCOP_TEMPLATE_DIR, "lib", "rubocop", "cop", "domain", "no_public_attribute_readers.rb")
  helper_after_cop = File.join(RUBOCOP_TEMPLATE_DIR, "lib", "rubocop", "cop", "rails", "helper_method_after_definition.rb")
  no_helper_method_cop = File.join(RUBOCOP_TEMPLATE_DIR, "lib", "rubocop", "cop", "rails", "no_helper_method.rb")
  no_helper_view_cop = File.join(RUBOCOP_TEMPLATE_DIR, "lib", "rubocop", "cop", "rails", "no_helper_methods_in_view_modules.rb")

  if File.exist?(template_rubocop_config)
    create_file ".rubocop.yml", File.read(template_rubocop_config), force: true
  end

  if File.exist?(template_rubocop_bin)
    create_file "bin/rubocop", File.read(template_rubocop_bin), force: true
    run "chmod +x bin/rubocop"
  end

  [
    ["lib/rubocop/cop/domain", domain_cop],
    ["lib/rubocop/cop/rails", helper_after_cop],
    ["lib/rubocop/cop/rails", no_helper_method_cop],
    ["lib/rubocop/cop/rails", no_helper_view_cop]
  ].each do |destination, source|
    next unless File.exist?(source)

    create_file File.join(destination, File.basename(source)), File.read(source), force: true
  end

  if File.exist?("config/application.rb")
    application_rb = File.read("config/application.rb")
    autoload_lib_line = '    config.autoload_lib(ignore: %w[assets tasks])'
    ignored_with_rubocop = '    config.autoload_lib(ignore: %w[assets tasks rubocop])'
    application_rb = application_rb.gsub(autoload_lib_line, ignored_with_rubocop)
    marker = /\n  end\nend\n\z/

    unless application_rb.include?("app/domain")
      append = "\n" +
        "    # Load domain, adapter, and system boundaries in both autoload and eager-load\n" +
        "    # paths so code loads consistently across environments.\n" +
        "    config.autoload_paths << Rails.root.join(\"app/domain\")\n" +
        "    config.autoload_paths << Rails.root.join(\"app/adapters\")\n" +
        "    config.autoload_paths << Rails.root.join(\"app/systems\")\n" +
        "    config.eager_load_paths << Rails.root.join(\"app/domain\")\n" +
        "    config.eager_load_paths << Rails.root.join(\"app/adapters\")\n" +
        "    config.eager_load_paths << Rails.root.join(\"app/systems\")\n" +
        "    config.generators do |g|\n" +
        "      g.test_framework :rspec\n" +
        "    end"

      if marker.match?(application_rb)
        application_rb.sub!(marker) { |match| "#{append}#{match}" }
      else
        puts "Unable to patch config/application.rb: expected end-of-class marker missing."
      end
      File.write("config/application.rb", application_rb)
    end
  end

  if File.exist?("config/ci.rb")
    gsub_file "config/ci.rb", 'step "Tests: Rails", "bin/rails test"', 'step "Tests: Rails", "bin/rspec"'
    gsub_file "config/ci.rb", 'step "Tests: Rails", "bundle exec rspec"', 'step "Tests: Rails", "bin/rspec"'
    gsub_file "config/ci.rb", 'step "Test: RSpec", "bundle exec rspec"', 'step "Test: RSpec", "bin/rspec"'
    gsub_file "config/ci.rb", '# step "Security: Importmap vulnerability audit", "bin/importmap audit"', 'step "Security: Importmap vulnerability audit", "bin/importmap audit"'
  end

  if File.exist?("app/views/layouts/application.html.erb")
    layout = File.read("app/views/layouts/application.html.erb")

    gsub_file(
      "app/views/layouts/application.html.erb",
      '<%= stylesheet_link_tag :app, "data-turbo-track": "reload" %>',
      '<%= stylesheet_link_tag :app, "data-turbo-track": Rails.env.production? ? "reload" : "" %>'
    )
    gsub_file(
      "app/views/layouts/application.html.erb",
      '<%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>',
      '<%= stylesheet_link_tag "application", "data-turbo-track": Rails.env.production? ? "reload" : "" %>'
    )

    unless layout.include?(%{<%= javascript_importmap_tags %>})
      gsub_file(
        "app/views/layouts/application.html.erb",
        "\n</head>",
        "\n    <%= javascript_importmap_tags %>\n</head>"
      )
    end
  end

  template_importmap_bin = File.join(IMPORTMAP_TEMPLATE_DIR, "bin", "importmap")
  if File.exist?(template_importmap_bin)
    create_file "bin/importmap", File.read(template_importmap_bin), force: true
    run "chmod +x bin/importmap"
  end

  if File.exist?("config/environments/development.rb")
    development_rb = File.read("config/environments/development.rb")

    unless development_rb.include?(%{config.hosts << "lvh.me"})
      marker = /Rails\.application\.configure do\n/
      insertion = "  # Allow local testing using lvh.me (including :3000).\n  config.hosts << \"lvh.me\"\n\n"

      if marker.match?(development_rb)
        development_rb.sub!(marker) { |match| "#{match}#{insertion}" }
        File.write("config/environments/development.rb", development_rb)
      else
        puts "Unable to patch config/environments/development.rb: expected Rails.application.configure marker missing."
      end
    end
  end

  create_file "spec/requests/base_template_architecture_spec.rb", <<~RUBY
    require "rails_helper"

    RSpec.describe "Base template setup", type: :request do
      it "eager-loads domain architecture directories" do
        expect(Rails.application.config.eager_load_paths).to include(
          Rails.root.join("app/domain"),
          Rails.root.join("app/adapters"),
          Rails.root.join("app/systems")
        )
      end
    end
  RUBY
end
