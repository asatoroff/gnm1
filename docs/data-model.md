# Data model

## Boundaries

Bundled educational content is immutable and versioned with the application. Learner-owned data is stored locally in SQLite. Content identifiers are stable string IDs and are never derived from display names.

Learning records use CRUD semantics. Test attempts are retained as separate history records.

## Entities

Course: id, title, description, level, contentVersion, status.

Module: id, courseId, title, sortOrder.

Lesson: id, moduleId, title, contentPath, estimatedMinutes, sortOrder, editorialStatus.

Article: id, title, category, contentPath, tags, updatedAt, editorialStatus.

Claim: id, statement, claimType, evidenceStatus, reviewedAt, sourceIds.

Source: id, title, authors, publication, publicationDate, doiOrUrl, sourceType.

LessonProgress: lessonId, status, lastPosition, completedAt, updatedAt.

TestAttempt: id, testId, startedAt, completedAt, score, totalQuestions.

TestResponse: attemptId, questionId, selectedAnswerIds, isCorrect, explanationViewed.

Bookmark: id, targetType, targetId, createdAt.

Note: id, targetType, targetId, body, createdAt, updatedAt.

AppSetting: key, value, updatedAt.

## Relationships

Course has many Modules; Module has many Lessons; Lesson has zero or one current progress record. TestAttempt has many TestResponses. A Claim can cite multiple Sources and a Source can support or challenge multiple Claims. Articles, lessons, and glossary terms can have bookmarks and notes.

## Integrity and migrations

- Enable SQLite foreign-key enforcement.
- Persist related updates transactionally.
- Store timestamps in UTC.
- Use explicit schema versions and tested migrations.
- Export user data in a versioned backup format.
- Validate a backup before replacing existing data.
- Bundled content updates must not erase notes, bookmarks, or progress.
