# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

def configure_rubocop_autoload_ignore
  application_file = "config/application.rb"
  content = File.read(application_file)
  return if content.match?(%r{config\.autoload_lib\(ignore: %w\[[^\]]*\brubocop\b})

  gsub_file(
    application_file,
    %r{config\.autoload_lib\(ignore: %w\[([^\]]*)\]\)},
    'config.autoload_lib(ignore: %w[\1 rubocop])'
  )
end

add_gem_unless_declared "rubocop", "group: %i[development test]"
add_gem_unless_declared "rubocop-erb", "group: %i[development test]"
add_gem_unless_declared "rubocop-rails", "group: %i[development test]"

configure_rubocop_autoload_ignore

replace_or_copy(
  ".rubocop.yml",
  File.read(File.join(rails_starter_template_root, "rubocop/.rubocop.yml"))
)
copy_file File.join(rails_starter_template_root, "rubocop/bin/rubocop"), "bin/rubocop"
directory File.join(rails_starter_template_root, "rubocop/lib"), "lib"

ensure_executable "bin/rubocop"
schedule_rubocop_autocorrect
