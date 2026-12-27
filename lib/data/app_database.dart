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
    return AppDatabase._(db);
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

  void close() => _db.dispose();
}
