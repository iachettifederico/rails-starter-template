# AGENTS

## Repo scope (important)
- This is the **Rails template generator repository**, not a generated Rails app output.
- Future app artifacts should be treated as generated outputs, not native source of this repo.

## Source-of-truth order
- Treat `README.md` as the entry index and `rails-template-blueprint.md` as implementation source of truth.
- If new instruction files are added later (for example `opencode.json`), read them before editing architecture-sensitive areas.

## Current state you should verify before coding
- This repository now contains a base template entrypoint, base template module, and local verification scripts.
- Do not assume Rails is installed globally in every environment; this repo intentionally uses `bundle exec rails` for generation tooling.

## Safe defaults to preserve from the blueprint
- This repo targets a reusable, private-team starter with strict separation of `app/domain`, `app/adapters`, and `app/systems` in generated apps.
- Database selection is intentionally explicit in `rails new` via `--database=...` and is not forced by the template.
- Required quality/security stack (future generated output) includes `bin/ci`, `brakeman`, `bundler-audit`, `rubocop`, `importmap audit`.

## High-signal investigation order for future sessions
- Read `README.md` and `rails-template-blueprint.md` first.
- Then inspect any root manifests/configs, CI config, and helper scripts before touching implementation.
- Prefer executable files (`script/`, `bin/`, `template.rb`, generated test harnesses) over prose when behavior differs.

## What to expect to add next
- First implementation target is M0 in `rails-template-blueprint.md` (template entrypoint + generator scaffolding).
- Keep this repo's edits focused on generator assets and do not introduce generated app semantics directly into repo root.
