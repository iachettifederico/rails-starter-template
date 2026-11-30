# Rails Template Blueprint (Private Team)

## What this is
- Build a reusable, private-team Rails 8.1 starter with an explicit domain-first architecture and practical defaults.
- Keep the scope implementation-ready: concrete module boundaries, clear milestones, and explicit acceptance checks.
- Preserve AI-friendly TDD flow: domain first, then Rails/Hotwire delivery, then UI polish, then QA.

## Repository identity and scope
- This repository is the **Rails template generator**, not a generated Rails application.
- It defines and packages all files, scripts, and checks used to generate new apps.
- Generated Rails apps are created by this repo's template pipeline (for example via `template.rb` and wrapper scripts), and are not committed back as the repository itself.

## Verified project context
- Current baseline is a template-generator repository with a working base template and verification scripts.
- `prompt.org` is ignored for execution planning (notes-only).
- `mi_viaje` remains the reference implementation (not modified by this template work).
- `mi_viaje` has an ignored local `graphify-out/` graph. The stored graph is stale relative to current HEAD (`9eefe20b` in graph metadata vs current `baf51f2`), so decisions are validated via source reads.

## Why this blueprint is the source of truth
Use this file as the controlling implementation plan for the template repo.

- `README.md` is project index only.
- This blueprint owns architecture choices, sequencing, and acceptance criteria.
- `prompt.org` remains private scratch context and is not used for final constraints.

## Core outcomes (non-negotiable)
- Database engine is explicitly chosen per generated app via `--database=...`.
- Clean separation of concerns:
  - `app/domain`: pure business policy and orchestration contracts.
  - `app/adapters`: infrastructure and persistence adapters.
- Rails delivery: request parsing, session wiring, rendering, routes, jobs, mailer, views; all application behavior enters through `app/systems` facades.
- OOP/TDD with explicit collaborators, command objects, and result objects.
- Hotwire-first interactions via Turbo + Stimulus + Importmap + Tailwind and auto reload in development.
- Generated baseline now self-heals missing importmap/turbo/stimulus scaffold files (`config/importmap.rb`, `app/javascript/application.js`, `javascript_importmap_tags`) before verification.
- Mobile-first, Hotwire Native contract-ready layouts and docs.
- Include and prewire mandatory gems: `awesome_print` and `ruby-lsp`.
- No speculative plugin framework; use explicit collaborator seams and composition roots.

## Design constraints (must not regress)
- No product-specific identity/domain nouns in starter core (e.g., admin, agent, traveler, reservation, branding, subdomain).
- No plaintext password logic in starter baseline (must use secure password strategy).
- No machine/absolute paths in generated output.
- No app-specific initialization in template default output.

## Domain architecture to preserve from reference
- Boundary discipline is explicit (`docs/domain-delivery-boundaries.md` in reference model).
- Domain commands return explicit result objects; adapters return domain objects.
- Rails controllers stay thin and map domain outcomes to response behavior.
- Authentication/session context is surfaced to views via shell/context objects, not direct session branching.
- `config/application.rb` pattern in reference (autoload + eager load for domain/adapters) is retained conceptually.

## Contradictions and risks to settle in implementation
- **Database strategy**: generated app should choose storage per project, while current reference and future use may differ.
  - Decision: keep the template database-agnostic and require `--database=...` for each generation.
- **`app/systems` composition root not present today in reference**: blueprint expects one.
  - Decision: add `app/systems` now as a first-class seam for composition; domain code remains in `app/domain`.
- **Auth flow coverage mismatch**: reference has sign-in/session patterns but no generic invite+reset baseline.
  - Decision: milestone 1 includes generic invite + sign-in + sign-out + reset as provisional scope.
- **ReActionView component strategy undefined** in reference.
  - Decision: ERB + ReActionView + local presentational/pattern partial conventions first.
- **Security/tooling breadth**: too many metrics can become noise.
  - Decision: keep Reek metrics advisory initially and gate on critical quality/security checks.

## Open design questions (answered now)

### 1) Domain remains in Rails app or becomes a gem?
- **Decision for v1**: keep `app/domain`, `app/adapters`, `app/systems` in each generated app.
- **Reasoning**: fastest onboarding, easier Rails conventions for TDD/reload, minimal release friction.
- **Future path**: create internal gem only if at least two real apps share substantial domain code and want centralized dependency versioning.

### 2) Component approach for Hotwire + ReActionView + local Tailwind
- **Decision**: start with local ERB conventions + small component/pattern helpers.
- Use `app/views/components`, `app/views/patterns`, and `app/presenters` as lightweight helpers for reusable rendering patterns.
- ReActionView stays on for template-level validation/improvement in development.
- No large framework replacement (e.g., ViewComponent) in v1.

### 3) Metrics tooling that is useful without arbitrariness
- Keep hard gates on:
  - `brakeman`
  - `bundler-audit`
  - `rubocop`
  - `importmap audit`
  - `bin/ci`
- Include `ruby-lsp` development dependency for local language-server workflows.
- Add Reek with a focused config for likely-value rules only (e.g., long method, duplicates, utility-method smell).
- Add metric output (`reek`, `rubycritic` if adopted later) as advisory unless noise is reduced and thresholds are stable.

### 4) Playwright smoke suite for every generated app
- Smoke should prove at minimum:
  - app boot path and landing page render
  - CSS/Tailwind class takes effect on a known page element
  - Stimulus controller interaction works
  - Turbo frame/stream path renders without JS errors
  - invite view renders
  - sign-in and sign-out paths work end-to-end in a generated seed or fixture flow
  - password-reset request + token form render correctly (no sensitive output)
  - mobile viewport has no horizontal overflow on main pages
  - no console errors on critical auth + home page routes

### 5) Private-team version pinning and consumption
- Add a wrapper command `bin/new-rails-app` that takes `--template-ref` or `--template-version`.
- Support immutable refs by default (tag or SHA).
- Recommended command shape:
  - `bin/new-rails-app my_app --template-version v0.1.0`
  - `bin/new-rails-app my_app --template-ref <commit-sha>`
- Track versions in `CHANGELOG.md` and template release tags.

## Repository layout (v1)

```text
.
âââ README.md
âââ CHANGELOG.md
âââ template.rb
âââ template/
â   âââ support.rb
â   âââ base.rb
â   âââ direnv.rb
â   âââ domain.rb
â   âââ rspec.rb
â   âââ hotwire.rb
â   âââ reactionview.rb
â   âââ tailwind.rb
â   âââ solid.rb
â   âââ starter_page.rb
â   âââ rubocop.rb
â   âââ quality.rb
âââ lib/
â   âââ rails_template/
â       âââ installer.rb
â       âââ context.rb
â       âââ copy_helpers.rb
â       âââ command_runner.rb
âââ templates/
â   âââ app/
â   âââ config/
â   âââ db/
â   âââ docs/
â   âââ spec/
â   âââ bin/
âââ script/
â   âââ generate_sandbox_app
â   âââ verify_template
â   âââ verify_feature_templates
âââ test/
â   âââ smoke/
â       âââ generated_app_spec.rb
âââ docs/
    âââ architecture/
    âââ milestones/
    âââ decision-log.md
    âââ generated-app-checklist.md
```

## Composable template execution
- `template.rb` is the cumulative entrypoint and applies feature templates in a stable order.
- Feature templates are named for what they install and can be applied directly with `bin/rails app:template LOCATION=/path/to/template/<feature>.rb`.
- The cumulative order is base, direnv, domain, RSpec, Hotwire, ReActionView, Tailwind, Solid components, starter page, RuboCop, then quality.
- RuboCop must remain immediately before quality in the cumulative entrypoint.
- Shared methods live in `template/support.rb`; loading support must not itself change the target app.
- Fresh apps generated through the cumulative entrypoint receive a curated, versionless Gemfile that preserves the selected database adapter.
- Feature templates and cumulative application to an existing app add declarations without rebuilding its Gemfile.
- Each feature must produce no target-app diff when reapplied immediately to its installed output.
- Every feature schedules a guarded final RuboCop autocorrection. Nested feature application must result in only one `bin/rubocop -A` run.
- Reapplying the cumulative template to a repository with an existing Git `HEAD` must preserve its lockfile and history.
- Feature ownership is explicit rather than merge-aware in this milestone. In particular, starter page, RuboCop, and quality assets can replace their owned files; conflict-aware updates remain future work.

## Module architecture to implement

### 1) Domain baseline
- Create and preload:
  - `app/domain`
  - `app/adapters`
  - `app/systems`
- Define initial domain contracts for auth, identity storage, notifications, and authorization.
- Provide in-memory implementations for domain specs.
- Add `spec/domain` and delivery specs under `spec/requests`.

### 2) Authentication + authorization (provisional scope)
- Generic account identity with email/password.
- Invite, sign-in, sign-out, and password reset as first-class flows.
- Add explicit invitation acceptance and secure token handling design.
- Domain holds decision/auth state; Rails adapts to session/response.

### 3) Email integration
- Domain notification interface.
- Concrete production adapter: Action Mailer + Active Job.
- SMTP defaults via environment-driven config.
- Keep mailer templates and locale keys in clear generic paths.

### 4) Hotwire and dev workflow
- Importmap + Turbo + Stimulus baseline.
- Minimal interactive Turbo + Stimulus example in the generated skeleton.
- keep `config/importmap.rb` integration operational.
- Ensure hot reload for HTML/CSS/JS.
- Add `hotwire-livereload` to generated development defaults and configure layout `data-turbo-track` to be production-only.

### 5) UI and design language
- Use ReActionView and Herb for development-time HTML ERB processing, validation, and debug output.
- Keep ReActionView in development/test groups and guard its initializer so production does not require the gem.
- Local Tailwind pattern library with:
  - tokens
  - forms, buttons, cards, alerts, tables, dialogs, empty states
  - mobile-first spacing and touch targets
  - accessibility defaults and focus styles
- Keep a small component/pattern demo path for QA.

### 6) Mobile contract and future Hotwire Native
- Add baseline contract artifacts under `config/hotwire_native/`.
- Document cookie/session and CSRF behavior for native shell integration.
- Scaffold future shell contract outputs (no native app builds in v1).

### 7) Workflow + tool stack
- Generate a concise managed `AGENTS.md` policy plus detailed auditable-development, workflow, boundary, checklist, and complete OOP/OOD/TDD heuristic documents.
- Require approved scope and domain contracts, per-behavior RED/GREEN/refactor/rerun evidence, fresh review, and Git worktree/index reconciliation before closure.
- Generate an auto-discovered OpenCode `ood-tdd` routing skill without local filesystem paths or runtime knowledge-base dependencies.
- Preserve unrelated `AGENTS.md` content when applying the workflow feature to an existing repository.
- Include wrapper checks and startup scripts for repeatable milestones.

## Security and hardening baseline
- Use secure password hashing (bcrypt or equivalent) and no plaintext password storage.
- Secure reset token handling and expiration policy.
- Session and cookie defaults suitable for private-team deployments.
- Rate-limit/auth-failure protections where feasible.
- CI gate order: `bin/ci`, `bin/rubocop`, `bin/bundler-audit`, `bin/importmap audit`, `bin/brakeman`.
- Domain tests define behavior first; delivery tests validate adapters.

## First implementation milestone (M0)

**Goal**: `template.rb` entrypoint and base generator that can create a Rails 8.1 app with baseline architecture and quality scaffolding.

### In scope
- Implement template entrypoint.
- Generate baseline directories: `app/domain`, `app/adapters`, `app/systems`, `spec/domain`, `spec/requests`.
- Configure autoload/eager-load for domain/adapters/systems.
- Add mandatory tooling (RSpec + quality + security + developer tooling wrappers).
- Add `awesome_print`, quality/security tooling, and the committed RSpec baseline (`.rspec`, spec helpers, `bin/rspec`).
- Add default `config.hosts << "lvh.me"` in development for local subdomain testing.
- Add committed devenv configuration (Ruby from `.ruby-version` via nixpkgs-ruby) and an `.envrc` that makes direnv load it.
- Integrate Hotwire/importmap, Tailwind, and development-time ReActionView validation.
- Add quality + smoke docs/checklist and `bin/ci` wrapper generation.
- Add OpenCode docs/commands with no absolute path assumptions.
- Add the composable `ai_workflow` feature immediately after the domain baseline.

### Out of scope (M0)
- Full auth implementation details.
- Full email templates and notification content.
- Hotwire Native generators.
- Full pattern library content beyond baseline contract.

### M0 acceptance criteria
- `rails new` via template produces a Rails 8.1 project with caller-selected database.
- Domain/adapters/systems directories exist and load in all envs.
- `bin/ci` exists and runs required checks.
- Baseline docs and generated app checklist present.
- `config/ci.rb` routes the test step through `bin/rspec`.
- Development host whitelist includes `lvh.me` for local testing.
- `.envrc`, `devenv.nix`, and `devenv.yaml` are committed, devenv uses the generated `.ruby-version`, none contains a user-specific absolute path, and devenv state (`.devenv*`, `devenv.local.*`) is ignored.
- No references to Mi Viaje-specific entities or absolute paths.
- Root agent policy, engineering guidance, and the OpenCode OOD/TDD skill are present and self-contained.
- Auditable workflow guidance requires system-only external entrypoints and evidence-led TDD without machine-local dependencies.
- No plaintext password handling in template defaults.

## Suggested next execution sequence
1. Keep each new capability in a named feature template.
2. Add feature-level repeated-application checks before including it in `template.rb`.
3. Preserve the cumulative fresh-generation verification and standalone feature verification.
4. Move to Milestone 1 (domain + generic auth baseline) using the same composable structure.

## Work-state snapshot
- Completed: milestone 0 generator, composable feature extraction, portable AI/OOP workflow guidance, standalone application support, and repeated-application verification.
- Active: planning the next named feature templates.
- Blocked: none.

## Reference files (for implementation only)
- `template.rb`
- `template/base.rb`
- `script/generate_sandbox_app`
- `script/verify_template`
- `AGENTS.md`
