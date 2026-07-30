# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

def git_head_exists?
  system("git", "rev-parse", "--verify", "HEAD", out: File::NULL, err: File::NULL)
end

def fresh_generation?
  !git_head_exists?
end

def detect_database_gem
  gemfile = File.read("Gemfile")

  %w[sqlite3 pg mysql2 trilogy].find do |gem_name|
    gemfile.match?(%r{^\s*gem\s+["']#{Regexp.escape(gem_name)}["']})
  end || "sqlite3"
end

def write_normalized_gemfile(database_gem)
  root_gems = {
    "awesome_print"      => nil,
    "bootsnap"           => "require: false",
    database_gem          => nil,
    "image_processing"   => nil,
    "importmap-rails"    => nil,
    "kamal"              => "require: false",
    "propshaft"          => nil,
    "puma"               => nil,
    "rails"              => nil,
    "solid_cable"        => nil,
    "solid_cache"        => nil,
    "solid_queue"        => nil,
    "stimulus-rails"     => nil,
    "tailwindcss-rails"  => nil,
    "thruster"           => "require: false",
    "turbo-rails"        => nil,
    "tzinfo-data"        => "platforms: %i[windows jruby]",
    "ruby-vips"          => nil,
  }
  development_test_gems = {
    "brakeman"       => "require: false",
    "bundler-audit"  => "require: false",
    "debug"          => 'platforms: %i[mri windows], require: "debug/prelude"',
    "flay"           => "require: false",
    "flog"           => "require: false",
    "reactionview"   => nil,
    "reek"           => "require: false",
    "rspec-rails"    => nil,
    "rubocop"        => "require: false",
    "rubocop-erb"    => "require: false",
    "rubocop-rails"  => "require: false",
    "rubycritic"     => "require: false",
  }
  development_gems = {
    "hotwire-livereload" => nil,
    "ruby-lsp"           => "require: false",
    "web-console"        => nil,
  }
  test_gems = {
    "capybara"           => nil,
    "selenium-webdriver" => nil,
  }

  gem_lines = lambda do |gems, indentation = ""|
    gems.sort.map do |gem_name, options|
      %(#{indentation}gem "#{gem_name}"#{", #{options}" if options})
    end
  end

  lines = ['source "https://rubygems.org"', ""]
  lines.concat gem_lines.call(root_gems)
  lines.concat ["", "group :development, :test do"]
  lines.concat gem_lines.call(development_test_gems, "  ")
  lines.concat ["end", "", "group :development do"]
  lines.concat gem_lines.call(development_gems, "  ")
  lines.concat ["end", "", "group :test do"]
  lines.concat gem_lines.call(test_gems, "  ")
  lines.concat ["end", ""]

  File.write("Gemfile", lines.join("\n"))
end

def write_development_hosts
  return if File.read("config/environments/development.rb").include?(%{config.hosts << "lvh.me"})

  inject_into_file(
    "config/environments/development.rb",
    "  config.hosts << \"lvh.me\"\n",
    after: "Rails.application.configure do\n"
  )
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

database_gem = detect_database_gem

if @rails_starter_cumulative_template && fresh_generation?
  write_normalized_gemfile(database_gem)
else
  add_gem_unless_declared "awesome_print"
  add_gem_unless_declared "ruby-lsp", "group: :development"
end

run "BUNDLE_GEMFILE= bundle install --quiet"

write_development_hosts

schedule_rubocop_autocorrect
