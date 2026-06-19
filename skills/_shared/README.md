# Shared Utilities

Reusable content fragments referenced by multiple skills. These eliminate duplication and provide a single source of truth for cross-cutting concerns.

| File | Purpose | Used by |
| ---- | ------- | ------- |
| [DOMAIN-AWARENESS.md](DOMAIN-AWARENESS.md) | Glossary + ADR checking boilerplate | tdd, diagnose, to-issues, to-prd, triage, improve-codebase-architecture, grill-with-docs |
| [ISSUE-TRACKER-PREREQUISITE.md](ISSUE-TRACKER-PREREQUISITE.md) | Issue tracker setup reminder | to-issues, to-prd, triage |
| [NO-FILE-PATHS.md](NO-FILE-PATHS.md) | "No stale paths" rule + prototype exception | to-issues, to-prd |
| [VERTICAL-SLICES.md](VERTICAL-SLICES.md) | Tracer bullet vertical slice rules | to-issues, tdd |
| [TESTING-PHILOSOPHY.md](TESTING-PHILOSOPHY.md) | Test behavior not implementation | tdd, to-prd, improve-codebase-architecture |

Skills reference these via relative path (e.g. `See [domain awareness](../../_shared/DOMAIN-AWARENESS.md)`).
