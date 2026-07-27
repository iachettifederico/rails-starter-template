# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

def install_solid_components
  run "BUNDLE_GEMFILE= bundle exec rails generate solid_cache:install" unless File.exist?("config/cache.yml")
  run "BUNDLE_GEMFILE= bundle exec rails generate solid_queue:install" unless File.exist?("config/queue.yml")
  run "BUNDLE_GEMFILE= bundle exec rails generate solid_cable:install" unless File.exist?("config/cable.yml")
end

add_gem_unless_declared "solid_cache"
add_gem_unless_declared "solid_queue"
add_gem_unless_declared "solid_cable"

run "BUNDLE_GEMFILE= bundle install --quiet"
install_solid_components
schedule_rubocop_autocorrect
