import 'package:flutter_test/flutter_test.dart';
import 'package:gnm_navigator/data/content_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ContentRepository', () {
    test('loads offline courses with unique lesson identifiers', () async {
      final courses = await ContentRepository().loadCourses();
      expect(courses, isNotEmpty);
      expect(courses.map((course) => course.id).toSet().length, courses.length);
      final lessons = courses.expand((course) => course.lessons).toList();
      expect(lessons, isNotEmpty);
      expect(lessons.map((lesson) => lesson.id).toSet().length, lessons.length);
      for (final lesson in lessons) {
        expect(lesson.title, isNotEmpty);
        expect(lesson.body, isNotEmpty);
        expect(lesson.readingMinutes, greaterThan(0));
        for (final question in lesson.quiz ?? <QuizQuestion>[]) {
          expect(question.options.length, greaterThanOrEqualTo(2));
          expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
          expect(question.explanation, isNotEmpty);
        }
      }
    });

    test('loads curated evidence references with valid web links', () async {
      final sources = await ContentRepository().loadSources();
      expect(sources, isNotEmpty);
      expect(sources.map((source) => source.id).toSet().length, sources.length);
      for (final source in sources) {
        expect(source.title, isNotEmpty);
        expect(source.organization, isNotEmpty);
        expect(Uri.tryParse(source.url)?.hasScheme, isTrue);
      }
    });

    test('loads searchable library entries with unique identifiers', () async {
      final entries = await ContentRepository().loadLibrary();
      expect(entries, isNotEmpty);
      expect(entries.map((entry) => entry.id).toSet().length, entries.length);
      for (final entry in entries) {
        expect(entry.title, isNotEmpty);
        expect(entry.body, isNotEmpty);
        expect(entry.sourceNote, isNotEmpty);
      }
    });
  });
}
