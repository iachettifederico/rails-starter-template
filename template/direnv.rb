# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

# devenv builds the environment; the committed .envrc makes direnv load it.
%w[.envrc devenv.nix devenv.yaml].each do |file|
  replace_or_copy(file, File.read(File.join(rails_starter_template_root, "direnv", file)))
end

gitignore_entries = File.read(".gitignore").lines.map(&:strip)
missing_entries = []
missing_entries << "!/.envrc" unless gitignore_entries.intersect?(%w[!.envrc !/.envrc])
missing_entries << "/.direnv/" unless gitignore_entries.intersect?(%w[.direnv/ /.direnv/])
missing_entries << "/.devenv*" unless gitignore_entries.intersect?(%w[.devenv* /.devenv*])
missing_entries << "/devenv.local.nix" unless gitignore_entries.intersect?(%w[devenv.local.nix /devenv.local.nix])
missing_entries << "/devenv.local.yaml" unless gitignore_entries.intersect?(%w[devenv.local.yaml /devenv.local.yaml])

unless missing_entries.empty?
  append_to_file(
    ".gitignore",
    "\n# Keep shared devenv/direnv config while ignoring generated state.\n#{missing_entries.join("\n")}\n"
  )
end

schedule_rubocop_autocorrect
