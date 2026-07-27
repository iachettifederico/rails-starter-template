# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

def write_development_hosts
  return if File.read("config/environments/development.rb").include?(%{config.hosts << "lvh.me"})

  inject_into_file(
    "config/environments/development.rb",
    "  config.hosts << \"lvh.me\"\n",
    after: "Rails.application.configure do\n"
  )
end

def clear_lockfile
  File.write("Gemfile.lock", "")
end

def ensure_initial_git_commit
  unless File.directory?(".git")
    run "git init"
  end

  if system("git", "rev-parse", "--verify", "HEAD", out: File::NULL, err: File::NULL)
    return
  end

  run "git add --all"

  commit_exit_code = system("git", "commit", "-m", "Initial commit", out: File::NULL, err: File::NULL)

  return if commit_exit_code

  raise "Unable to create initial commit. Ensure Git user.name and user.email are configured."
end

def git_head_exists?
  system("git", "rev-parse", "--verify", "HEAD", out: File::NULL, err: File::NULL)
end

add_gem_unless_declared "awesome_print"
add_gem_unless_declared "ruby-lsp", "group: :development"

run "BUNDLE_GEMFILE= bundle install --quiet"

write_development_hosts

schedule_rubocop_autocorrect
