import 'dart:convert';

import 'package:flutter/services.dart';

/// Immutable course content bundled with the application.
class Course {
  const Course({
    required this.id,
    required this.title,
    required this.description,
    required this.level,
    required this.lessons,
  });

  final String id;
  final String title;
  final String description;
  final String level;
  final List<Lesson> lessons;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    required this.readingMinutes,
    this.quiz,
  });

  final String id;
  final String title;
  final String summary;
  final String body;
  final int readingMinutes;
  final List<QuizQuestion>? quiz;
}

class QuizQuestion {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class LibraryEntry {
  const LibraryEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.body,
    required this.sourceNote,
  });

  final String id;
  final String title;
  final String category;
  final String body;
  final String sourceNote;
}

/// Loads and indexes offline educational content.
class ContentRepository {
  Future<List<Course>> loadCourses() async {
    final raw = await rootBundle.loadString('assets/content/courses.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (json['courses'] as List<dynamic>).map((item) {
      final map = item as Map<String, dynamic>;
      final lessons = (map['lessons'] as List<dynamic>).map((lesson) {
        final data = lesson as Map<String, dynamic>;
        final questions = data['quiz'] as List<dynamic>?;
        return Lesson(
          id: data['id'] as String,
          title: data['title'] as String,
          summary: data['summary'] as String,
          body: data['body'] as String,
          readingMinutes: data['readingMinutes'] as int,
          quiz: questions?.map((q) {
            final value = q as Map<String, dynamic>;
            return QuizQuestion(
              question: value['question'] as String,
              options: (value['options'] as List<dynamic>).cast<String>(),
              correctIndex: value['correctIndex'] as int,
              explanation: value['explanation'] as String,
            );
          }).toList(),
        );
      }).toList();
      return Course(
        id: map['id'] as String,
        title: map['title'] as String,
        description: map['description'] as String,
        level: map['level'] as String,
        lessons: lessons,
      );
    }).toList();
  }

  Future<List<ReferenceSource>> loadSources() async {
    final raw = await rootBundle.loadString('assets/content/sources.json');
    final json = jsonDecode(raw) as List<dynamic>;
    return json.map((item) {
      final map = item as Map<String, dynamic>;
      return ReferenceSource(
        id: map['id'] as String,
        title: map['title'] as String,
        organization: map['organization'] as String,
        category: map['category'] as String,
        description: map['description'] as String,
        url: map['url'] as String,
        language: map['language'] as String,
      );
    }).toList();
  }

  Future<List<LibraryEntry>> loadLibrary() async {
    final raw = await rootBundle.loadString('assets/content/library.json');
    final json = jsonDecode(raw) as List<dynamic>;
    return json.map((item) {
      final map = item as Map<String, dynamic>;
      return LibraryEntry(
        id: map['id'] as String,
        title: map['title'] as String,
        category: map['category'] as String,
        body: map['body'] as String,
        sourceNote: map['sourceNote'] as String,
      );
    }).toList();
  }
}

class ReferenceSource {
  const ReferenceSource({
    required this.id,
    required this.title,
    required this.organization,
    required this.category,
    required this.description,
    required this.url,
    required this.language,
  });

  final String id;
  final String title;
  final String organization;
  final String category;
  final String description;
  final String url;
  final String language;
}
