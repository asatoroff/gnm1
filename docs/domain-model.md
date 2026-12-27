# Domain model

## Scope

The app models educational content, learner progress, knowledge checks, personal notes, and the provenance/evidence status of claims. It does not model diseases, patient records, diagnoses, clinical recommendations, or causal links between symptoms and personal conflicts.

## Core vocabulary

- Course: a structured learning path.
- Module: an ordered group of lessons.
- Lesson: a learning unit with content and objectives.
- Claim: a specific statement that can be traced and assessed.
- Evidence status: editorial assessment of the support for a claim.
- Source: a traceable publication or primary document.
- Test attempt: a learner's recorded completion of a knowledge check.
- Progress: persisted completion state for learning content.
- Bookmark: a saved reference to content.
- Note: learner-authored text linked to content.

## Learning workflow

Course -> Module -> Lesson -> Read -> Review sources -> Answer knowledge check -> Mark complete.

A lesson can be not started, in progress, or completed. Reopening a completed lesson does not erase its completion. Test attempts are retained as separate records.

## Evidence status

Evidence labels apply to individual claims, not automatically to an entire article:
- established;
- limited or mixed evidence;
- not supported or contradicted by reliable evidence;
- historical or conceptual description;
- not yet assessed.

These labels are editorial metadata, not clinical advice.

## Representative flow

1. The learner opens a course.
2. The app loads bundled content and local progress.
3. The learner reads a lesson and reviews linked sources.
4. The learner completes a knowledge check.
5. The app stores the attempt and progress locally.
6. The progress screen reflects the updated state.
