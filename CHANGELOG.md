# Changelog

## Unreleased

- Upgrade the generator and generated apps to Ruby 4.0.10 and Rails 8.1.4.1.
- Stop adding `ruby-vips` (libvips bindings) to the generated Gemfile.
- Generate `devenv.nix` and `devenv.yaml` so devenv builds each app's environment (Ruby pinned by `.ruby-version`) and direnv loads it; ignore devenv state.
- Run feature-template `bundle install` outside the generator's Bundler environment so generation works with an empty gem home.
- Add auditable-development workflow guidance to generated apps, including domain-contract gates, behavior evidence ledgers, system-only external entrypoints, fresh review, and Git reconciliation.
- Add a composable `ai_workflow` feature that generates a human-first development workflow, domain/delivery boundaries, a development checklist, and the complete `Diseno a la Gorra` OOP/OOD/TDD heuristic ledger with source provenance.
- Add a concise managed policy block to generated root `AGENTS.md` while preserving unrelated existing instructions.
- Add an auto-discovered `.opencode/skills/ood-tdd/SKILL.md` router without machine-local Dojo, Graphify, or configuration dependencies.

## v0.2.0

- Split the cumulative template into independently applicable feature templates for base setup, domain architecture, RSpec, Hotwire, Tailwind, Solid components, the starter page, RuboCop, and remaining quality tooling.
- Keep `template.rb` as the ordered cumulative entrypoint, with RuboCop applied immediately before quality.
- Make feature Gemfile changes additive and idempotent instead of rebuilding the complete Gemfile.
- Restore the curated Gemfile for fresh cumulative generation while keeping existing-app feature installation additive.
- Append missing Solid gem declarations in sorted order.
- Ensure `hotwire-livereload` is auto-required so its development middleware and browser client are active.
- Add a composable ReActionView feature with development-only ERB interception and debug mode.
- Run one guarded `bin/rubocop -A` callback after feature installation when RuboCop is available.
- Preserve `Gemfile.lock` and Git history when applying the cumulative template to a repository that already has a commit.
- Add `script/verify_feature_templates` to verify standalone feature installation, second-run idempotence, cumulative reapplication, and the complete quality suite.
- Add direnv setup for the generator and a composable feature with a committed `.envrc` that loads `${HOME}/myNixOS` using the project's Ruby version while keeping `.direnv/` ignored.

## v0.1.6

- Add `hotwire-livereload` to generated app defaults in development, including conditional `data-turbo-track` layout handling for non-production reload behavior.

## v0.1.7

- Fix generator environment contamination (`BUNDLE_GEMFILE`) so `rails new` can run `importmap:install`, `turbo:install`, and `stimulus:install` inside generated apps.
- Make generated apps install/importmap Hotwire scaffolding when missing and require `config/importmap.rb`, `app/javascript/application.js`, and `javascript_importmap_tags` in verification.

## v0.1.5

- Add a committed `template/importmap/bin/importmap` helper and re-enable the generated `config/ci.rb` importmap audit step to keep `Security: Importmap vulnerability audit` active.
- Extend verification to require the generated CI importmap audit step and `bin/importmap` executable.

## v0.1.4

- Add reusable RSpec baseline assets to generated apps (copied from `mi_viaje` commit baseline):
  - `.rspec`
  - `spec/spec_helper.rb`
  - `spec/rails_helper.rb`
  - `bin/rspec`
- Update generated `config/ci.rb` test step to invoke `bin/rspec`.
- Expand `script/verify_template` to validate copied RSpec config assets.

## v0.1.3

- Permit `lvh.me` in generated app development host whitelist by default via `config/environments/development.rb`.

## v0.1.2

- Add `ruby-lsp` to generated application dev dependencies (versionless, `group: :development`, `require: false`) for LSP workflows.
- Extend verification to reject version-constrained `ruby-lsp` entries in generated Gemfiles.

## v0.1.1

- Add RuboCop baseline assets mirrored from Mi Viaje:
  - `.rubocop.yml` copied into generated apps
  - `bin/rubocop` wrapper copied into generated apps
  - custom domain/rails RuboCop cops copied into generated apps
  - versionless quality gems in base template (`rubocop`, `rubocop-rails`, `rubocop-erb`, `brakeman`, `bundler-audit`, `rspec-rails`)
- Improve `script/generate_sandbox_app` to run `bundle exec rails` from the repo root while generating into a target directory.

## v0.1.0

- Add base template entrypoint (`template.rb`).
- Add initial reusable base template (`template/base.rb`) with:
  - domain-first directories (`app/domain`, `app/adapters`, `app/systems`)
  - spec layout directories (`spec/domain`, `spec/requests`, `spec/support`)
  - mandatory base gems (`awesome_print`, `rspec-rails`, `bundler-audit`, `brakeman`, `rubocop`, `rubocop-rails`, `rubocop-erb`)
  - eager-load/autoload paths for the base architecture directories
  - RSpec generator wiring
  - `config/ci.rb` test step switched to `bundle exec rspec`
- Add local verification scripts:
  - `script/generate_sandbox_app`
  - `script/verify_template`
