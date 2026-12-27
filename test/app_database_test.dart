import 'package:flutter_test/flutter_test.dart';
import 'package:gnm_navigator/data/app_database.dart';

void main() {
  group('AppDatabase', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase.inMemory();
    });

    tearDown(() {
      db.close();
    });

    test('persists lesson progress, bookmarks, notes and quiz attempts', () async {
      await db.setLessonCompleted('lesson_a', true);
      await db.toggleBookmark('lesson_a');
      await db.saveNote('lesson_a', 'My learning note');
      await db.saveQuizAttempt('lesson_a', 2, 3);

      expect(db.completedLessons(), contains('lesson_a'));
      expect(db.bookmarks(), contains('lesson_a'));
      expect(db.notes().single['body'], 'My learning note');
      expect(db.quizAttempts().single['score'], 2);
    });

    test('updates and deletes notes', () async {
      await db.saveNote('lesson_a', 'Old text');
      final id = db.notes().single['id'] as int;
      await db.updateNote(id, 'Updated text');
      expect(db.notes().single['body'], 'Updated text');

      await db.deleteNote(id);
      expect(db.notes(), isEmpty);
    });

    test('exports and restores a versioned backup', () async {
      await db.setLessonCompleted('lesson_a', true);
      await db.toggleBookmark('term_a');
      await db.saveNote('lesson_a', 'A saved thought');
      await db.saveQuizAttempt('lesson_a', 1, 2);
      final backup = db.exportJson();

      final restored = AppDatabase.inMemory();
      addTearDown(restored.close);
      await restored.importJson(backup);

      expect(restored.completedLessons(), contains('lesson_a'));
      expect(restored.bookmarks(), contains('term_a'));
      expect(restored.notes().single['body'], 'A saved thought');
      expect(restored.quizAttempts().single['score'], 1);
    });

    test('rejects unsupported backup versions without changing data', () async {
      await db.saveNote('lesson_a', 'Keep this');
      expect(
        () => db.importJson('{"schemaVersion":99}'),
        throwsA(isA<FormatException>()),
      );
      expect(db.notes().single['body'], 'Keep this');
    });
  });
}
