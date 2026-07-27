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

        <body class="bg-stone-50 text-slate-900 antialiased">
          <main class="relative min-h-screen overflow-hidden px-6 py-16 sm:px-8 lg:px-12">
            <div class="pointer-events-none absolute inset-0 -z-10">
              <div class="absolute left-1/2 top-0 h-72 w-72 -translate-x-1/2 rounded-full bg-sky-200/40 blur-3xl"></div>
              <div class="absolute right-0 top-24 h-64 w-64 rounded-full bg-emerald-200/30 blur-3xl"></div>
            </div>

            <div class="mx-auto flex min-h-[calc(100vh-8rem)] w-full max-w-4xl items-center">
              <%= yield %>
            </div>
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
      <section class="w-full rounded-3xl border border-slate-200 bg-white/90 p-8 shadow-sm backdrop-blur sm:p-10 lg:p-12">
        <div class="flex flex-wrap items-center gap-3 text-sm">
          <span class="inline-flex items-center rounded-full bg-emerald-50 px-3 py-1 font-medium text-emerald-700 ring-1 ring-inset ring-emerald-200">
            Ready to build
          </span>
          <span class="text-slate-500">Rails starter template</span>
        </div>

        <div class="mt-6 space-y-4">
          <h1 class="text-4xl font-semibold tracking-tight text-slate-950 sm:text-5xl"><%= content_for?(:title) ? content_for(:title) : "#{module_name}" %></h1>
          <p class="max-w-2xl text-lg leading-8 text-slate-600">Your generated app is ready.</p>
        </div>

        <div class="mt-10 grid gap-4 sm:grid-cols-2">
          <div class="rounded-2xl bg-slate-50 p-5 ring-1 ring-slate-200">
            <p class="text-sm font-medium text-slate-500">Start here</p>
            <p class="mt-2 text-sm leading-6 text-slate-700">Open <span class="font-medium text-slate-900">app/views/home/index.html.erb</span> to replace this page with your product.</p>
          </div>

          <div class="rounded-2xl bg-slate-50 p-5 ring-1 ring-slate-200">
            <p class="text-sm font-medium text-slate-500">Next step</p>
            <p class="mt-2 text-sm leading-6 text-slate-700">Wire up your first feature in <span class="font-medium text-slate-900">app/controllers/home_controller.rb</span> or add a new page.</p>
          </div>
        </div>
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
