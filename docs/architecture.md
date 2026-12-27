# Application architecture

## Overview

GNM Navigator uses a feature-driven layered architecture. Flutter's recommended separation between UI and data layers is followed, with views kept free of persistence and domain rules.

Presentation (Views) -> Application (ViewModels / commands) -> Domain (entities / policies) -> Data (repositories / local sources) -> SQLite and bundled JSON/Markdown content.

## Feature structure

lib/app, lib/core, lib/design, lib/shared, and lib/features/<feature> are the top-level boundaries. Each feature is divided into presentation, application, domain, and data where those layers are needed.

The foundation commit establishes app composition, routing, design tokens, and feature presentation entry points. Database repositories and feature-level domain/application layers are introduced in subsequent milestones.

## State and persistence

Ordinary CRUD is used for settings, notes, bookmarks, course metadata, lesson progress, and test attempts. Test attempts are retained as history records, not as a general event log.

Drift/SQLite is the selected local persistence approach. Bundled course and reference content is versioned JSON/Markdown and is read-only at runtime. User-generated data is stored separately from bundled content.

## Offline contract

All core learning content is packaged with the app. Reading lessons, browsing the glossary, taking tests, saving notes, and updating progress must not require network access. External links to source publications may require connectivity, but bibliographic metadata remains available offline.

## Data flow

1. A view sends a user action to its ViewModel.
2. The ViewModel invokes a repository interface.
3. The repository validates and persists the change.
4. The repository exposes updated domain data.
5. The ViewModel maps it to immutable UI state.

## Persistence and recovery

Meaningful user changes must be committed transactionally before the UI presents them as saved. The app resumes from the latest persisted progress and settings. Database schema changes require versioned migrations and tests.

## Testing

Unit tests cover domain policies and ViewModels. Database integration tests cover repositories, transactions, migrations, and backup/restore. Widget tests cover navigation, interaction, semantics, and key empty/error states. Normal CI must not depend on live external services.
