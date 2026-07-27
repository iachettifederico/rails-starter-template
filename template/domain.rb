# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

def configure_domain_load_paths
  application_file = "config/application.rb"
  content = File.read(application_file)
  paths = %w[domain adapters systems]
  configuration = paths.flat_map do |path|
    [
      %(    config.autoload_paths << Rails.root.join("app/#{path}")),
      %(    config.eager_load_paths << Rails.root.join("app/#{path}")),
    ]
  end
  missing_configuration = configuration.reject { |line| content.include?(line.strip) }

  return if missing_configuration.empty?

  load_defaults = %r{^\s*config\.load_defaults[^\n]*\n}
  insertion_point = content.match?(load_defaults) ? load_defaults : "  class Application < Rails::Application\n"

  insert_into_file(
    application_file,
    "#{missing_configuration.join("\n")}\n",
    after: insertion_point
  )
end

empty_directory "app/domain"
empty_directory "app/adapters"
empty_directory "app/systems"
empty_directory "spec/domain"
empty_directory "spec/requests"
empty_directory "spec/support"

configure_domain_load_paths
schedule_rubocop_autocorrect
