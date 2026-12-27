# Product roadmap

Product boundary: GNM Navigator is an educational and critical-reference app, not a medical diagnostic or treatment tool.

## Version 2.0 implementation

### Delivered foundation
- Flutter application identity and Android package identity.
- Feature-oriented structure, Riverpod and go_router.
- Material 3 light/dark/system appearance settings.
- Five primary navigation sections plus search, saved items, sources and settings.

### Delivered offline learning
- Three courses and thirteen lessons in bundled JSON.
- Course catalogue, course detail and lesson reading screens.
- Local lesson completion and course progress.
- Knowledge checks with explanations and saved quiz attempts.

### Delivered reference and practice tools
- Searchable glossary/reference library.
- Global search across lessons, library entries and external sources.
- Curated evidence-methodology reference catalogue.
- Learning exercises with locally saved responses.

### Delivered learner data
- Local SQLite persistence for progress, bookmarks, notes and quiz attempts.
- Saved-items screen with bookmark removal and note edit/delete.
- Versioned JSON backup export and restore.
- Automated content, database and widget tests.

## Remaining release work
- Inventory and selectively rewrite the complete legacy case and reference library; the current course set is a curated educational replacement, not a full legacy content migration.
- Add claim-level citations and editorial evidence-status metadata to every health-related assertion.
- Expand lesson and quiz coverage after editorial review.
- Conduct accessibility and real-device layout testing.
- Verify CI and Android release build, then configure production signing outside the repository.
- Review sensitive content with qualified subject-matter professionals before public release.

## Explicit non-goals
Medical diagnosis or treatment recommendation; symptom-to-conflict inference; mandatory account or cloud backend; automatic medical interpretation of user-entered symptoms.
