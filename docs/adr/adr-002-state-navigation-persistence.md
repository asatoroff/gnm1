# ADR-002: Adopt Riverpod, go_router, and local SQLite persistence

## Status

Accepted

## Context

The product is expanding from a single-file Flutter prototype into an offline educational application with multiple independent sections, durable learning progress, local notes, and a versioned reference library. The project needs testable dependency boundaries and predictable navigation while preserving an Android-first scope.

## Decision

Use Riverpod for dependency injection and UI/application state, go_router for top-level navigation, and Drift over SQLite for learner-owned local data. Use conventional CRUD for settings, notes, bookmarks, and progress; retain test attempts as append-only history records. Bundle read-only learning content as versioned JSON and Markdown assets.

## Consequences

- Feature screens can be tested independently from storage implementations.
- Router and dependencies have explicit lifecycles.
- SQLite provides transactions, relational integrity, and schema migrations.
- Drift adds code generation and migration discipline; generated files must remain consistent with schema definitions.
- No backend or account is required for the first release.
- Cloud synchronization, if ever added, requires a separate ADR and conflict-resolution design.
