# frozen_string_literal: true

apply File.join(__dir__, "support.rb") unless defined?(RAILS_STARTER_TEMPLATE_ROOT)

AI_WORKFLOW_START_MARKER = "<!-- rails-starter-template:ai-workflow:start -->"
AI_WORKFLOW_END_MARKER = "<!-- rails-starter-template:ai-workflow:end -->"

def install_ai_workflow_policy
  policy_path = File.join(rails_starter_template_root, "ai_workflow/agents-policy.md")
  managed_block = [AI_WORKFLOW_START_MARKER, File.read(policy_path).strip, AI_WORKFLOW_END_MARKER].join("\n")
  existing = File.exist?("AGENTS.md") ? File.read("AGENTS.md") : ""
  start_count = existing.scan(AI_WORKFLOW_START_MARKER).length
  end_count = existing.scan(AI_WORKFLOW_END_MARKER).length

  content = if start_count.zero? && end_count.zero?
              [existing.rstrip, managed_block].reject(&:empty?).join("\n\n") + "\n"
            elsif start_count == 1 && end_count == 1 &&
                  existing.index(AI_WORKFLOW_START_MARKER) < existing.index(AI_WORKFLOW_END_MARKER)
              pattern = /#{Regexp.escape(AI_WORKFLOW_START_MARKER)}.*?#{Regexp.escape(AI_WORKFLOW_END_MARKER)}/m
              existing.sub(pattern, managed_block)
            else
              raise "Cannot update AGENTS.md: malformed Rails Starter ai_workflow markers"
            end

  replace_or_copy("AGENTS.md", content) unless existing == content
end

def install_ai_workflow_assets
  source_root = File.join(rails_starter_template_root, "ai_workflow")
  relative_paths = [
    "docs/engineering/auditable-development-workflow.md",
    "docs/engineering/development-workflow.md",
    "docs/engineering/domain-delivery-boundaries.md",
    "docs/engineering/oop-heuristics.md",
    "docs/engineering/development-checklist.md",
    ".opencode/skills/ood-tdd/SKILL.md",
  ]

  relative_paths.each do |relative_path|
    destination = relative_path
    FileUtils.mkdir_p(File.dirname(destination))
    replace_or_copy(destination, File.read(File.join(source_root, relative_path)))
  end
end

install_ai_workflow_policy
install_ai_workflow_assets
schedule_rubocop_autocorrect
