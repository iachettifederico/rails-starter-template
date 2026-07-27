# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

def configure_rspec_generators
  application_file = "config/application.rb"
  return if File.read(application_file).include?("g.test_framework :rspec")

  inject_into_file(
    application_file,
    <<~RUBY.indent(4),

      config.generators do |g|
        g.test_framework :rspec
      end
    RUBY
    before: %r{^  end\nend\n?\z}
  )
end

add_gem_unless_declared "rspec-rails", "group: %i[development test]"

copy_file File.join(rails_starter_template_root, "rspec/.rspec"), ".rspec"
copy_file File.join(rails_starter_template_root, "rspec/bin/rspec"), "bin/rspec"
copy_file File.join(rails_starter_template_root, "rspec/spec/spec_helper.rb"), "spec/spec_helper.rb"
copy_file File.join(rails_starter_template_root, "rspec/spec/rails_helper.rb"), "spec/rails_helper.rb"

ensure_executable "bin/rspec"
configure_rspec_generators
schedule_rubocop_autocorrect
