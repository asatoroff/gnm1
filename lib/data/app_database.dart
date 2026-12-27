import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

/// Local SQLite store for learner-owned data.
class AppDatabase {
  AppDatabase._(this._db);

  final Database _db;

  static Future<AppDatabase> open() async {
    final dir = await getApplicationDocumentsDirectory();
    final db = sqlite3.open(p.join(dir.path, 'gnm_navigator.db'));
    _createSchema(db);
    return AppDatabase._(db);
  }

  /// Creates an isolated in-memory database for automated tests.
  static AppDatabase inMemory() {
    final db = sqlite3.openInMemory();
    _createSchema(db);
    return AppDatabase._(db);
  }

  static void _createSchema(Database db) {
    db.execute('PRAGMA foreign_keys = ON');
    db.execute('''
      CREATE TABLE IF NOT EXISTS lesson_progress (
        lesson_id TEXT PRIMARY KEY,
        completed_at TEXT NOT NULL
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS bookmarks (
        content_id TEXT PRIMARY KEY,
        created_at TEXT NOT NULL
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content_id TEXT NOT NULL,
        body TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS quiz_attempts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        quiz_id TEXT NOT NULL,
        score INTEGER NOT NULL,
        total INTEGER NOT NULL,
        completed_at TEXT NOT NULL
      )
    ''');
  }

  Set<String> completedLessons() => _db
      .select('SELECT lesson_id FROM lesson_progress')
      .map((row) => row['lesson_id'] as String)
      .toSet();

  Future<void> setLessonCompleted(String id, bool completed) async {
    if (completed) {
      _db.execute(
        'INSERT OR REPLACE INTO lesson_progress (lesson_id, completed_at) VALUES (?, ?)',
        [id, DateTime.now().toIso8601String()],
      );
    } else {
      _db.execute('DELETE FROM lesson_progress WHERE lesson_id = ?', [id]);
    }
  }

  Set<String> bookmarks() => _db
      .select('SELECT content_id FROM bookmarks')
      .map((row) => row['content_id'] as String)
      .toSet();

  Future<void> toggleBookmark(String id) async {
    final exists = _db.select(
      'SELECT content_id FROM bookmarks WHERE content_id = ?',
      [id],
    ).isNotEmpty;
    if (exists) {
      _db.execute('DELETE FROM bookmarks WHERE content_id = ?', [id]);
    } else {
      _db.execute(
        'INSERT INTO bookmarks (content_id, created_at) VALUES (?, ?)',
        [id, DateTime.now().toIso8601String()],
      );
    }
  }

  List<Map<String, Object?>> notes() => _db
      .select('SELECT id, content_id, body, updated_at FROM notes ORDER BY updated_at DESC')
      .map((row) => Map<String, Object?>.from(row))
      .toList();

  Future<void> updateNote(int id, String body) async {
    _db.execute(
      'UPDATE notes SET body = ?, updated_at = ? WHERE id = ?',
      [body, DateTime.now().toIso8601String(), id],
    );
  }

  Future<void> deleteNote(int id) async {
    _db.execute('DELETE FROM notes WHERE id = ?', [id]);
  }

  List<Map<String, Object?>> bookmarkEntries() => _db
      .select('SELECT content_id, created_at FROM bookmarks ORDER BY created_at DESC')
      .map((row) => Map<String, Object?>.from(row))
      .toList();

  Future<void> saveNote(String contentId, String body) async {
    _db.execute(
      'INSERT INTO notes (content_id, body, updated_at) VALUES (?, ?, ?)',
      [contentId, body, DateTime.now().toIso8601String()],
    );
  }

  Future<void> saveQuizAttempt(String quizId, int score, int total) async {
    _db.execute(
      'INSERT INTO quiz_attempts (quiz_id, score, total, completed_at) VALUES (?, ?, ?, ?)',
      [quizId, score, total, DateTime.now().toIso8601String()],
    );
  }

  List<Map<String, Object?>> quizAttempts() => _db
      .select('SELECT quiz_id, score, total, completed_at FROM quiz_attempts ORDER BY completed_at DESC')
      .map((row) => Map<String, Object?>.from(row))
      .toList();


  /// Serializes learner-owned records for manual backup.
  String exportJson() {
    final payload = <String, Object?>{
      'schemaVersion': 1,
      'lessonProgress': _db.select('SELECT lesson_id, completed_at FROM lesson_progress')
          .map((row) => {'lessonId': row['lesson_id'], 'completedAt': row['completed_at']}).toList(),
      'bookmarks': _db.select('SELECT content_id, created_at FROM bookmarks')
          .map((row) => {'contentId': row['content_id'], 'createdAt': row['created_at']}).toList(),
      'notes': _db.select('SELECT content_id, body, updated_at FROM notes')
          .map((row) => {'contentId': row['content_id'], 'body': row['body'], 'updatedAt': row['updated_at']}).toList(),
      'quizAttempts': _db.select('SELECT quiz_id, score, total, completed_at FROM quiz_attempts')
          .map((row) => {'quizId': row['quiz_id'], 'score': row['score'], 'total': row['total'], 'completedAt': row['completed_at']}).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Replaces learner-owned records after validating a versioned backup.
  Future<void> importJson(String source) async {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic> || decoded['schemaVersion'] != 1) {
      throw const FormatException('Неподдерживаемый формат резервной копии.');
    }
    List<Map<String, dynamic>> records(String key) {
      final value = decoded[key];
      if (value is! List) throw FormatException('Некорректный раздел $key.');
      return value.map((item) {
        if (item is! Map) throw FormatException('Некорректная запись в $key.');
        return Map<String, dynamic>.from(item);
      }).toList();
    }

    final progress = records('lessonProgress');
    final savedBookmarks = records('bookmarks');
    final savedNotes = records('notes');
    final attempts = records('quizAttempts');
    _db.execute('BEGIN TRANSACTION');
    try {
      _db.execute('DELETE FROM lesson_progress');
      _db.execute('DELETE FROM bookmarks');
      _db.execute('DELETE FROM notes');
      _db.execute('DELETE FROM quiz_attempts');
      for (final item in progress) {
        _db.execute(
          'INSERT INTO lesson_progress (lesson_id, completed_at) VALUES (?, ?)',
          [item['lessonId'] as String, item['completedAt'] as String],
        );
      }
      for (final item in savedBookmarks) {
        _db.execute(
          'INSERT INTO bookmarks (content_id, created_at) VALUES (?, ?)',
          [item['contentId'] as String, item['createdAt'] as String],
        );
      }
      for (final item in savedNotes) {
        _db.execute(
          'INSERT INTO notes (content_id, body, updated_at) VALUES (?, ?, ?)',
          [item['contentId'] as String, item['body'] as String, item['updatedAt'] as String],
        );
      }
      for (final item in attempts) {
        _db.execute(
          'INSERT INTO quiz_attempts (quiz_id, score, total, completed_at) VALUES (?, ?, ?, ?)',
          [item['quizId'] as String, item['score'] as int, item['total'] as int, item['completedAt'] as String],
        );
      }
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  void close() => _db.dispose();
}
