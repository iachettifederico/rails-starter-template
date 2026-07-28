# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

def install_importmap_stack
  importmap_missing = !File.exist?("config/importmap.rb") ||
                      !File.exist?("app/javascript/application.js") ||
                      !File.exist?("app/javascript/controllers/application.js")

  if importmap_missing
    run "BUNDLE_GEMFILE= bundle exec rails importmap:install"
    run "BUNDLE_GEMFILE= bundle exec rails stimulus:install:importmap"
    run "BUNDLE_GEMFILE= bundle exec rails turbo:install:importmap"
  end

  return if File.exist?("bin/importmap") && !importmap_missing

  remove_file "bin/importmap" if File.exist?("bin/importmap")
  copy_file File.join(rails_starter_template_root, "importmap/bin/importmap"), "bin/importmap"
  ensure_executable "bin/importmap"
end

def configure_hotwire_layout
  layout_file = "app/views/layouts/application.html.erb"
  return unless File.exist?(layout_file)

  content = File.read(layout_file)
  conditional_tracking = '"data-turbo-track": Rails.env.production? ? "reload" : ""'

  unless content.include?(conditional_tracking)
    content.sub!(
      /(<%=\s*stylesheet_link_tag[^\n]*),\s*"data-turbo-track":\s*"reload"([^\n]*%>)/,
      "\\1, #{conditional_tracking}\\2"
    )
  end

  unless content.include?("javascript_importmap_tags")
    content.sub!(%r{^(\s*)</head>}, "\\1  <%= javascript_importmap_tags %>\n\\1</head>")
  end

  File.write(layout_file, content)
end

def ensure_hotwire_livereload_autoload
  add_gem_unless_declared "hotwire-livereload", "group: :development"

  gemfile = File.read("Gemfile")
  updated_gemfile = gemfile.gsub(/^\s*gem\s+["']hotwire-livereload["'].*$/) do |declaration|
    declaration.gsub(/,\s*require:\s*false/, "")
  end

  File.write("Gemfile", updated_gemfile) if updated_gemfile != gemfile
end

add_gem_unless_declared "importmap-rails"
add_gem_unless_declared "stimulus-rails"
add_gem_unless_declared "turbo-rails"
ensure_hotwire_livereload_autoload

run "BUNDLE_GEMFILE= bundle install --quiet"

install_importmap_stack
configure_hotwire_layout
schedule_rubocop_autocorrect
