# Human-First Development Workflow

## Purpose

People own intent, judgment, implementation decisions, review decisions, and shipping responsibility. AI agents help clarify and execute approved work; they do not turn a single request into an unreviewed design.

## Session Flow

1. Capture the desired user or business outcome in plain language.
2. Define the thinnest useful scope, explicit exclusions, constraints, tradeoffs, risks, and measurable acceptance criteria.
3. Check the layer contract in `docs/engineering/domain-delivery-boundaries.md`.
4. Obtain explicit human approval for the scope and design before implementation.
5. Implement the approved slice through the relevant passes.
6. Verify acceptance criteria, review the diff, run checks, and correct failures.
7. Record decisions, remaining risks, and deferred work when they will matter later.

Architecture indexes or code graphs may be used for orientation when the project provides them. They never replace repository source: verify exact behavior in the files before editing.

## Default Pass Order

### 1. Scope Pass

- State the problem and desired outcome.
- Produce functional and non-functional acceptance criteria.
- Identify assumptions, constraints, risks, and open questions.
- Split work into the smallest independently valuable slice.
- Do not make premature framework or implementation commitments.

### 2. Domain/OOP/TDD Pass

- Start business behavior in `app/domain` and tests in `spec/domain`.
- Identify objects, responsibilities, collaborators, invariants, lifecycle, and failure contracts.
- Decide persistence policy as part of domain behavior rather than as a controller or ORM convenience.
- Select relevant guidance from `docs/engineering/oop-heuristics.md`.
- Use a failing test, minimal passing behavior, then deliberate refactoring.

### 3. Rails Delivery Pass

- Implement routes, controllers, forms, jobs, and views around approved domain contracts.
- Keep request parsing, response mapping, sessions, and rendering in delivery code.
- Keep controllers thin and prefer Hotwire/Turbo before custom JavaScript when it fits the interaction.
- If a required domain contract is missing, return to the domain pass.

### 4. UI/Design Pass

- Implement the approved presentation without redefining business behavior.
- Verify mobile-first behavior, accessibility, responsive layout, focus states, labels, contrast, and interaction feedback.

UI discovery may precede Rails implementation only when a human explicitly approves it as a discovery exercise. Domain policy still cannot migrate into the UI.

### 5. Review/QA Pass

- Review against acceptance criteria and the domain/delivery boundary.
- Prioritize behavioral regressions, security, failure paths, and missing valuable tests.
- Run focused checks while iterating and `bin/ci` before closure.
- Report each criterion as passed, partial, or missing.
- Identify blockers, risks, rollout concerns, and follow-up ownership.

No slice is complete until Review/QA is reconciled or its exceptions are explicitly accepted.

## Handoffs

Every pass should leave a short handoff containing:

- Decisions and why they were made.
- Assumptions and alternatives considered.
- Contracts added or changed.
- Checks run and their results.
- Risks, unresolved questions, and the next responsible pass.

## Standard Commands

Use the commands that exist in the generated project:

```bash
bin/setup --skip-server
bin/rspec
bin/rubocop
bin/ci
```

## Provenance

Adapted into generic project guidance from these source workflow documents:

- `ai-development-process.md`
- `dev-checklist.md`
- `domain-delivery-boundaries.md`

Product-specific roles and filesystem assumptions were intentionally removed.
