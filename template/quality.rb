# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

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

%w[
  brakeman
  bundler-audit
  flay
  flog
  reek
  rubycritic
].each do |gem_name|
  add_gem_unless_declared gem_name, "group: %i[development test]"
end

write_ci_config

replace_or_copy("Makefile", File.read(File.join(rails_starter_template_root, "Makefile")))
replace_or_copy(".reek.yml", File.read(File.join(rails_starter_template_root, ".reek.yml")))
replace_or_copy(".rubycritic.yml", File.read(File.join(rails_starter_template_root, ".rubycritic.yml")))
replace_or_copy(".flayignore", File.read(File.join(rails_starter_template_root, ".flayignore")))

copy_file File.join(rails_starter_template_root, "bin/bundler-audit"), "bin/bundler-audit"
copy_file File.join(rails_starter_template_root, "bin/brakeman"), "bin/brakeman"
copy_file File.join(rails_starter_template_root, "bin/ci"), "bin/ci"
copy_file File.join(rails_starter_template_root, "spec/requests/base_template_architecture_spec.rb"), "spec/requests/base_template_architecture_spec.rb"

ensure_executable "bin/bundler-audit"
ensure_executable "bin/brakeman"
ensure_executable "bin/ci"

run "BUNDLE_GEMFILE= bundle install --quiet"
schedule_rubocop_autocorrect
