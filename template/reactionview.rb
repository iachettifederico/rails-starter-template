# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

add_gem_unless_declared "reactionview", "group: %i[development test]"

run "BUNDLE_GEMFILE= bundle install --quiet"

replace_or_copy(
  "config/initializers/reactionview.rb",
  <<~RUBY
    if defined?(ReActionView)
      ReActionView.configure do |config|
        # Process HTML ERB templates with Herb during development.
        config.intercept_erb = Rails.env.development?
        config.debug_mode = Rails.env.development?

        # Validation defaults to :raise in test and :overlay otherwise.
        # config.validation_mode = :overlay
      end
    end
  RUBY
)

schedule_rubocop_autocorrect
