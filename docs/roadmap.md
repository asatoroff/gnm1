# Product roadmap

Product boundary: GNM Navigator is an educational and critical-reference app, not a medical diagnostic or treatment tool.

## Version 2.0

### M2.0 — Foundation
- Rename package and Android application identity.
- Establish feature-driven Flutter structure.
- Add Riverpod and go_router.
- Establish Material 3 light/dark themes.
- Replace template widget test.
- Publish product, architecture, data, and editorial documentation.

Exit criteria: app starts, five primary navigation destinations work, and CI validates the baseline.

### M2.1 — Local data foundation
- Implement Drift database and schema migrations.
- Add content manifest loader and validation.
- Add repositories for courses, progress, bookmarks, and notes.
- Add restart/recovery and migration tests.

Exit criteria: local learner data survives app restart and content loads offline.

### M2.2 — Learning experience
- Implement course, module, and lesson screens.
- Implement lesson progress and knowledge checks.
- Persist test attempts and explanations.
- Add course resume and progress dashboard.

Exit criteria: introductory course can be completed offline with durable progress.

### M2.3 — Reference library
- Implement glossary, articles, sources, tags, and cross-links.
- Add full-text search.
- Add claim-level evidence labels and editorial metadata.

Exit criteria: search covers all published local content and health claims have traceable review metadata.

### M2.4 — Content release
- Inventory and rewrite legacy materials.
- Publish reviewed introductory curriculum.
- Review high-risk health topics.
- Add attributed diagrams with accessible alternatives.

Exit criteria: all shipped materials pass editorial and safety review.

### M2.5 — Release readiness
- Backup and restore.
- Accessibility review.
- Offline, performance, and data migration tests.
- Signed Android release build and release documentation.

## Priorities

Must: offline learning, durable progress, course content, searchable library, evidence labels, safe content boundaries.

Should: bookmarks, notes, test history, export/import, accessibility refinements.

Could: cloud sync, accounts, instructor tools, multi-language support.

## Explicit non-goals

Medical diagnosis or treatment recommendation; symptom-to-conflict inference; mandatory account or cloud backend; iOS, web, and desktop builds in the first release.
