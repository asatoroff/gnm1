# Technology stack

## Platform and framework

- Platform: Android for the first release.
- Framework: Flutter.
- Language: Dart.
- UI: Material 3.

## Architecture

- Feature-driven layered architecture, aligned with Flutter Views/ViewModels/Repositories/Services guidance.
- Riverpod (flutter_riverpod) for dependency injection and UI/application state.
- go_router with stateful indexed navigation branches.

## Persistence and content

- Drift over SQLite for relational local data and schema migrations.
- path_provider and path for local file locations.
- Bundled learning content uses versioned JSON manifests and Markdown documents.
- Core learning and learner-owned data are available offline.

## Quality

- very_good_analysis for static analysis.
- flutter_test for unit and widget tests.
- build_runner and drift_dev for generated database code.
- GitHub Actions with the repository-pinned mise toolchain.

## Dependency policy

New packages need an explicit use case, active maintenance, compatible licensing, and acceptable Android size/platform impact. Signing keys, credentials, and machine-specific SDK paths must never be committed.

## Implementation status

The foundation milestone introduces Riverpod, go_router, Drift/SQLite dependencies, app routing, Material 3 themes, and primary section screens. Database schema, repositories, content loading, and persistence are scheduled for the next milestone.
