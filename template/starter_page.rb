# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

def write_layout_file(module_name)
  replace_or_copy(
    "app/views/layouts/application.html.erb",
    <<~ERB,
      <!DOCTYPE html>
      <html>
        <head>
          <title><%= content_for(:title) || "#{module_name}" %></title>
          <meta name="viewport" content="width=device-width,initial-scale=1">
          <meta name="apple-mobile-web-app-capable" content="yes">
          <meta name="application-name" content="#{module_name}">
          <meta name="mobile-web-app-capable" content="yes">
          <%= csrf_meta_tags %>
          <%= csp_meta_tag %>

          <%= stylesheet_link_tag :app, "data-turbo-track": Rails.env.production? ? "reload" : "" %>
          <%= javascript_importmap_tags %>
        </head>

        <body>
          <main class="container mx-auto mt-28 px-5 flex">
            <%= yield %>
          </main>
        </body>
      </html>
    ERB
  )
end

def write_landing_page(module_name)
  empty_directory "app/controllers"
  empty_directory "app/views/home"

  replace_or_copy(
    "app/controllers/home_controller.rb",
    <<~RUBY,
      class HomeController < ApplicationController
        def index
        end
      end
    RUBY
  )

  replace_or_copy(
    "app/views/home/index.html.erb",
    <<~ERB,
      <section class="space-y-4">
        <h1 class="text-3xl font-bold"><%= content_for?(:title) ? content_for(:title) : "#{module_name}" %></h1>
        <p class="text-gray-700">Your generated app is ready.</p>
      </section>
    ERB
  )
end

def write_root_route
  routes = File.read("config/routes.rb")

  return if routes.match?(%r{^\s*root\s+"home#index"}m)

  if routes.match?(%r{^\s*#\s*root\s+"[^"]+"}m)
    gsub_file("config/routes.rb", %r{^\s*#\s*root\s+"[^"]+"$}, '  root "home#index"')
    return
  end

  if routes.match?(%r{^\s*root\s+"[^"]+"}m)
    gsub_file("config/routes.rb", %r{^\s*root\s+"[^"]+"$}, '  root "home#index"')
    return
  end

  insert_into_file("config/routes.rb", "  root \"home#index\"\n", before: /end\s*$/)
end

module_name = module_name_from_application
write_layout_file module_name
write_landing_page module_name
write_root_route
schedule_rubocop_autocorrect
