# Product vision

## Executive summary

GNM Navigator is an Android-first, offline educational platform for studying the history, vocabulary, and internal claims of German New Medicine (GNM), alongside critical examination of those claims against contemporary scientific and medical sources. It is designed for learners who need structured courses, a searchable reference library, knowledge checks, and durable local learning progress.

## Product positioning

GNM Navigator is a structured learning environment for understanding the GNM concept and critically evaluating its claims.

The product is not a diagnostic or treatment application, a substitute for physicians or mental-health professionals, an endorsement of GNM as an evidence-based medical system, a tool that infers disease causes from symptoms or personal conflicts, or a clinical decision-support system.

## Target users

Primary users are Russian-speaking adults who want a structured, source-aware educational resource about GNM as a historical/alternative conceptual system and its relationship to established medical knowledge. Secondary users include educators, researchers, and critical readers who need a consistent glossary, references, and teaching scenarios.

The first release is not optimized for clinical practitioners seeking treatment protocols or users expecting diagnosis or medical care.

## Product philosophy

Core learning workflows work without an account or network connection. Courses, reference content, bookmarks, notes, settings, and progress are stored locally. No analytics, advertising, or third-party tracking is enabled by default.

## Design principles

- Separate claims from evidence: GNM-specific statements are identified as claims of the concept.
- Source before certainty: health-related claims require traceable sources and editorial assessment.
- Offline by default: core content and learner data remain available without internet.
- Progress belongs to the learner: meaningful activity is saved locally and can be exported.
- Accessible learning: text scaling, screen-reader semantics, contrast, and clear navigation are baseline requirements.

## Risks and mitigations

- Medical misinformation: mandatory claim-level review, visible evidence labels, and clear product boundaries.
- Content drift: versioned content manifests and editorial review dates.
- Offline data loss: transactional persistence, tested backups, and migrations.
- Scope growth: milestone-based roadmap and explicit non-goals.

## Success metrics

- The introductory course can be completed entirely offline.
- Progress survives process termination and app restart.
- Every published health-related claim has a source and editorial status.
- Search returns relevant lessons, glossary entries, and articles.
- No critical navigation, accessibility, or data-loss defects remain at release.
