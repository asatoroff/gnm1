# Data model

## Boundaries
Bundled educational content is immutable JSON shipped with the application. Learner-owned data is stored locally in SQLite. Content identifiers are stable string IDs and are never derived from display names.

## Bundled content entities
Course: id, title, description, level, lessons.

Lesson: id, title, summary, body, readingMinutes, optional quiz.

QuizQuestion: question, options, correctIndex, explanation.

LibraryEntry: id, title, category, body, sourceNote.

ReferenceSource: id, title, organization, category, description, url, language.

## Learner-owned SQLite records
lesson_progress: lesson_id, completed_at.

bookmarks: content_id, created_at.

notes: id, content_id, body, updated_at.

quiz_attempts: id, quiz_id, score, total, completed_at.

## Relationships
A course contains lessons. A lesson can have an optional set of quiz questions. Learner records refer to stable lesson or library-entry identifiers. Notes may also refer to exercise identifiers. Quiz attempts are retained as history records.

## Integrity and backup
- Enable SQLite foreign-key enforcement for future relational constraints.
- Persist backup restoration transactionally.
- Store timestamps as ISO 8601 strings.
- Export user data in a versioned JSON backup format.
- Validate a backup before replacing existing data.
- Bundled content updates must not erase notes, bookmarks or progress.
