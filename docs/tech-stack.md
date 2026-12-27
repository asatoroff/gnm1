# Technology stack

## Platform and framework
- Platform: Android-first, with Flutter portability retained.
- Framework: Flutter 3.44.6, pinned through mise.
- Language: Dart.
- UI: Material 3 with light, dark and system appearance modes.

## Application architecture
- Feature-oriented Flutter structure.
- Riverpod for dependency injection and application state.
- go_router for navigation and nested navigation branches.
- JSON assets for versioned offline course, glossary and source catalogues.

## Persistence and content
- SQLite through sqlite3 FFI for learner-owned records.
- sqlite3_flutter_libs for Android native SQLite support.
- path_provider and path for local database storage.
- shared_preferences for lightweight appearance settings.
- Bundled JSON for courses, lessons, glossary entries and external evidence references.
- url_launcher for opening external references; core catalogue remains offline.

## Quality
- very_good_analysis for static analysis.
- flutter_test for unit and widget tests.
- GitHub Actions for formatting, analysis, tests and Android release APK.
- mise for reproducible Flutter and lefthook tool versions.

## Dependency policy
New packages need an explicit use case, active maintenance, compatible licensing, and acceptable Android size/platform impact. Signing keys, credentials, and machine-specific SDK paths must never be committed.

## Implementation status
The app currently includes offline learning, local progress, quizzes, notes, bookmarks, backup/restore, global search, source catalogue and appearance settings. Drift code generation is not used; the active persistence layer is SQLite via sqlite3 FFI.
