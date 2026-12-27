# Application architecture

## Overview
GNM Navigator uses a feature-oriented Flutter architecture. UI screens are separated from local persistence and bundled content loading.

Presentation -> Riverpod providers and feature commands -> repositories -> SQLite and bundled JSON.

## Feature structure
- `lib/app`: application composition, providers and routing.
- `lib/design`: Material 3 theme definitions.
- `lib/data`: local SQLite database and bundled content repository.
- `lib/shared`: reusable presentation components.
- `lib/features/home`: home and appearance settings.
- `lib/features/learning`: course catalogue, course details and lesson reading.
- `lib/features/library`: glossary, global search and external evidence references.
- `lib/features/practice`: exercises and knowledge checks.
- `lib/features/progress`: learning statistics, saved items, notes and backup/restore.

## State and persistence
Riverpod providers expose course content, library entries, reference sources, lesson completion, bookmarks, notes, quiz attempts and selected theme mode.

SQLite stores learner-owned records:
- lesson completion;
- bookmarks;
- notes and exercise responses;
- quiz attempts.

Bundled course, glossary and reference content is immutable JSON. User-generated data is stored separately from bundled content. Appearance mode is stored in shared preferences.

## Offline contract
All core learning content is packaged with the app. Reading lessons, browsing the glossary, taking tests, saving notes and updating progress do not require network access. External links to source publications require connectivity, but bibliographic metadata remains available offline.

## Data flow
1. A view reads application state through Riverpod.
2. A user action calls a local repository/database operation.
3. SQLite commits the change.
4. The affected provider is invalidated and reloads the updated data.
5. The view renders the new state.

## Persistence and recovery
Learner data is stored in the application documents directory. The progress screen exports a versioned JSON backup to the clipboard and restores it through a validated import flow. Restore replaces learner-owned records in a SQLite transaction. Invalid backup data is rejected and rolled back.

## Testing
Unit tests validate bundled content shape and SQLite operations, including note editing/deletion and backup/restore. Widget tests cover app startup and primary navigation. CI runs formatting, static analysis and Flutter tests.
