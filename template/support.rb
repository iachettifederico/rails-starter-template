# frozen_string_literal: true

RAILS_STARTER_TEMPLATE_ROOT = File.expand_path(__dir__) unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

# Child Bundler commands must derive their lockfile from the generated app Gemfile.
ENV.delete("BUNDLE_LOCKFILE")

# The generator runs under `bundle exec`, so its RUBYOPT (-rbundler/setup) would make the
# child `bundle install` resolve the generated Gemfile before installing anything.
def bundle_install_generated_app
  install = -> { run "BUNDLE_GEMFILE= bundle install --quiet" }
  defined?(Bundler) ? Bundler.with_unbundled_env(&install) : install.call
end

def rails_starter_template_root
  RAILS_STARTER_TEMPLATE_ROOT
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

def add_gem_unless_declared(gem_name, options = nil)
  gemfile = File.read("Gemfile")
  return if gemfile.match?(%r{^\s*gem\s+["']#{Regexp.escape(gem_name)}["']})

  declaration = %(gem "#{gem_name}")
  declaration += ", #{options}" if options
  append_to_file "Gemfile", "\n#{declaration}\n"
end

def schedule_rubocop_autocorrect
  return if @rails_starter_rubocop_autocorrect_scheduled

  @rails_starter_rubocop_autocorrect_scheduled = true
  after_bundle do
    run "BUNDLE_GEMFILE= bin/rubocop -A" if File.executable?("bin/rubocop")
  end
end
