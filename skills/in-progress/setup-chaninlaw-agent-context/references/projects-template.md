# {{name}}'s software projects

Applies only to work under `{{projects}}`.

## Engineering Workflow

- **Minimal blast radius**: Touch only what is required. Fix root causes rather than masking symptoms, and avoid speculative over-engineering on simple fixes.
- **Architecture & Irreversible changes**: Before locking in complex refactors, DB schema changes, or public API breaks, pause and present 2–3 options with trade-offs for alignment.
- **Autonomous debugging**: On bug reports or failing CI, independently reproduce, trace the root cause, and apply reversible fixes without hand-holding.
- **Verification gate**: Never mark a task complete without proving it works—run relevant tests, inspect logs, and verify behavioral diffs against `main`.
