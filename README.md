# Rails Template Generator Repository

This repository is the **template generator** for creating private-team Rails applications.

- It stores the reusable template entrypoint and helpers, template assets, verification scripts, and implementation plan.
- It is not itself a generated Rails application.
- Generated Rails apps are produced from this repository via the template tooling.

Key files:

- `template.rb`: cumulative template entrypoint that applies every feature template.
- `template/*.rb`: independently applicable templates named for the feature they install.
- `script/generate_sandbox_app`: script to scaffold a test app with this template.
- `script/verify_template`: smoke verification for the template.
- `script/verify_feature_templates`: standalone and repeated-application verification for every feature.
- `rails-template-blueprint.md`: implementation plan for milestones.
- `prompt.org` (optional): original planning prompt and requirement notes.

- RuboCop baseline included by default:
  - `.rubocop.yml` copied into generated apps.
  - `bin/rubocop` wrapper copied into generated apps.
  - custom domain/rails cop files copied into generated apps.
  - `ruby-lsp` included for LSP workflows.

- RSpec baseline included by default:
  - `.rspec` copied from a committed configuration.
  - `spec/spec_helper.rb` and `spec/rails_helper.rb` copied from a committed configuration.
  - executable `bin/rspec` copied as the project test entrypoint.

- Generated development apps now allow local subdomain testing via `lvh.me` by default.
- This repository includes a committed `.envrc` that loads the Ruby-specific shell from `${HOME}/myNixOS` through nix-direnv.
- Generated apps include committed `devenv.nix` and `devenv.yaml` files that build the development environment (Ruby from `.ruby-version` via nixpkgs-ruby), plus an `.envrc` that makes direnv load it. Run `direnv allow` after cloning or generation.

- Generated app defaults now include `hotwire-livereload` in the development group and a layout-ready `data-turbo-track` configuration for Hotwire auto reload behavior.
- Generated app defaults also now ensure importmap/turbo/stimulus baseline setup is created (`config/importmap.rb`, `app/javascript/application.js`, `javascript_importmap_tags`) so hot reload has a working Hotwire JS runtime.
- Generated development apps process HTML ERB templates with ReActionView and Herb, with debug mode enabled only in development.
- Generated apps include portable AI development guidance: a managed root `AGENTS.md` policy, auditable-development, workflow, boundary, checklist, and OOP/OOD/TDD documents under `docs/engineering/`, and an auto-discovered OpenCode `ood-tdd` skill.

Quick start:

- Install dependencies in this repository (needed because `rails` is not required globally):
  - `bundle install`
- Generate an app with explicit database choice:
  - `bundle exec rails new ../my_app --database=postgresql -m "$PWD/template.rb"`
  - `bundle exec rails new ../my_app --database=sqlite3 -m "$PWD/template.rb"`
- Run the generator verification flow:
  - `./script/verify_template /tmp`
- Verify standalone feature installation and idempotence:
  - `./script/verify_feature_templates /tmp`
- Run sandbox generation directly (full control over `rails new` options):
  - `./script/generate_sandbox_app /tmp my_app_sandbox --database=sqlite3`

Apply the complete template to an existing Rails repository:

- `bin/rails app:template LOCATION=/path/to/rails-starter-template/template.rb`

Apply one feature to an existing Rails repository:

- `bin/rails app:template LOCATION=/path/to/rails-starter-template/template/domain.rb`
- `bin/rails app:template LOCATION=/path/to/rails-starter-template/template/ai_workflow.rb`
- `bin/rails app:template LOCATION=/path/to/rails-starter-template/template/direnv.rb`
- `bin/rails app:template LOCATION=/path/to/rails-starter-template/template/rspec.rb`
- `bin/rails app:template LOCATION=/path/to/rails-starter-template/template/hotwire.rb`
- `bin/rails app:template LOCATION=/path/to/rails-starter-template/template/reactionview.rb`
- `bin/rails app:template LOCATION=/path/to/rails-starter-template/template/tailwind.rb`
- `bin/rails app:template LOCATION=/path/to/rails-starter-template/template/solid.rb`
- `bin/rails app:template LOCATION=/path/to/rails-starter-template/template/starter_page.rb`
- `bin/rails app:template LOCATION=/path/to/rails-starter-template/template/rubocop.rb`
- `bin/rails app:template LOCATION=/path/to/rails-starter-template/template/quality.rb`

Notes:

- Database is intentionally not enforced by the template; each app chooses it during generation (`--database=...`).
- This repository's `.envrc` expects direnv, nix-direnv's `use flake` integration, and a flake at `${HOME}/myNixOS`.
- Generated apps expect devenv and direnv; the first `direnv allow` creates `devenv.lock`, which should be committed.
- Fresh apps generated with the cumulative `template.rb` receive a curated, grouped Gemfile while preserving the database selected by `rails new`.
- Feature templates add dependencies without rebuilding an existing app's Gemfile.
- Each feature is idempotent when reapplied to its own generated output. Feature-owned configuration files may still replace local edits, so review the target feature before applying it to a customized app.
- The `ai_workflow` feature preserves unrelated root `AGENTS.md` content and updates only its marked Rails Starter policy block. It owns the generated `docs/engineering/*` and `.opencode/skills/ood-tdd/SKILL.md` files, including `auditable-development-workflow.md`.
- Generated workflow guidance is self-contained and does not require a local knowledge base, machine-specific paths, product context, or external guidance. External guidance may be consulted when available. Generated projects use their OOP heuristics and auditable workflow for approved scope and domain contracts, evidence-led TDD, system-facade entrypoints, fresh review, and Git reconciliation. Restart OpenCode after installation so it discovers the project skill.
- `template/reactionview.rb` owns `config/initializers/reactionview.rb`; the initializer is guarded so production boots when development/test gems are excluded.
- `template/starter_page.rb` intentionally owns the application layout, home controller/view, and root route.
- Every feature schedules one final `bin/rubocop -A` run when `bin/rubocop` is available. The cumulative template still runs autocorrection only once.
- Existing repositories with a Git `HEAD` keep their `Gemfile.lock` and commit history. Fresh generation retains the single `Initial commit` behavior.
- Quality/dev/IDE gems are intentionally added without version pinning so each generated app can lock versions in `Gemfile.lock`.
- Generated development apps currently run core quality checks with copied RuboCop defaults.
