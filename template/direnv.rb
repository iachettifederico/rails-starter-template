# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

replace_or_copy(
  ".envrc",
  File.read(File.join(rails_starter_template_root, "direnv/.envrc"))
)

gitignore_entries = File.read(".gitignore").lines.map(&:strip)
missing_entries = []
missing_entries << "!/.envrc" unless gitignore_entries.intersect?(%w[!.envrc !/.envrc])
missing_entries << "/.direnv/" unless gitignore_entries.intersect?(%w[.direnv/ /.direnv/])

unless missing_entries.empty?
  append_to_file(
    ".gitignore",
    "\n# Keep shared direnv config while ignoring generated state.\n#{missing_entries.join("\n")}\n"
  )
end

schedule_rubocop_autocorrect
