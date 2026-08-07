# Development Checklist

## Before Implementation

- [ ] State the desired outcome in one sentence.
- [ ] Define the thinnest useful scope and explicit exclusions.
- [ ] Capture constraints, tradeoffs, risks, and acceptance criteria.
- [ ] Read the relevant layer and OOP heuristic sections.
- [ ] Obtain explicit approval for the scope and design.

## Domain/OOP/TDD

- [ ] Identify the invariant or uncertainty that should fail first.
- [ ] Choose model-first or an end-to-end tracer based on that uncertainty.
- [ ] Keep objects valid from creation and collaborators explicit.
- [ ] Put behavior and set-level rules in the object that owns them.
- [ ] Run a small failing test, minimal implementation, then refactor on green.
- [ ] Test observable behavior, failure identity, and invariant preservation.

## Delivery

- [ ] Keep Rails code as a thin adapter around domain/system contracts.
- [ ] Keep parsing, coercion, sessions, status, and rendering at the edge.
- [ ] Return to the domain pass if delivery exposes missing policy.
- [ ] Verify routes and user-visible failure paths when they change.
- [ ] Check responsive behavior and accessibility for UI changes.

## Review And Handoff

- [ ] Map each acceptance criterion to passed, partial, or missing evidence.
- [ ] Review the diff for boundary violations, regressions, and unnecessary scope.
- [ ] Run focused tests and `bin/ci`.
- [ ] Summarize changed files and checks with their results.
- [ ] Record assumptions, risks, and deferred follow-up work.

## Provenance

Adapted into generic project guidance from `dev-checklist.md` and `ai-development-process.md`.
