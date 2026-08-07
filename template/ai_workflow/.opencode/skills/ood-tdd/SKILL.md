---
name: ood-tdd
description: Use for domain modeling, invariants, aggregates, object lifecycle, persistence boundaries, refactoring, exceptions, or TDD and test design in this Rails project.
---

# OOD/TDD Workflow

Use the project's engineering guidance as contextual heuristics, not dogma.

1. Confirm the approved outcome, scope, and acceptance criteria from `docs/engineering/development-workflow.md`.
2. Read `docs/engineering/domain-delivery-boundaries.md` when the work crosses domain, adapter, system, persistence, or Rails delivery layers.
3. Read only the relevant sections of `docs/engineering/oop-heuristics.md` for the current design uncertainty.
4. State which heuristics govern this slice and any tension or exception that changes their application.
5. Choose the TDD entry point by uncertainty: model-first for domain uncertainty, or an end-to-end tracer for integration uncertainty.
6. Execute a small failing test, minimal passing implementation, and deliberate refactoring on green.
7. Verify observable behavior, failure contracts, invariant preservation, layer boundaries, and acceptance criteria.
8. Report checks run, assumptions, risks, and deferred work.

Do not expose internal state solely for tests, put business policy in Rails delivery code, or turn semantic design judgments into mechanical rules.
