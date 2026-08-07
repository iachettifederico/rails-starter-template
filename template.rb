ENV.delete("BUNDLE_GEMFILE")

@rails_starter_cumulative_template = true

apply File.join(__dir__, "template/base.rb")
apply File.join(__dir__, "template/direnv.rb")
apply File.join(__dir__, "template/domain.rb")
apply File.join(__dir__, "template/ai_workflow.rb")
apply File.join(__dir__, "template/rspec.rb")
apply File.join(__dir__, "template/hotwire.rb")
apply File.join(__dir__, "template/reactionview.rb")
apply File.join(__dir__, "template/tailwind.rb")
apply File.join(__dir__, "template/solid.rb")
apply File.join(__dir__, "template/starter_page.rb")
apply File.join(__dir__, "template/rubocop.rb")
apply File.join(__dir__, "template/quality.rb")

after_bundle do
  unless git_head_exists?
    clear_lockfile
    ensure_initial_git_commit
  end
end
