import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gnm_navigator/app/providers.dart';

class CourseScreen extends ConsumerWidget {
  const CourseScreen({required this.courseId, super.key});
  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesProvider);
    final completed = ref.watch(completedLessonsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Курс')),
      body: courses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Не удалось загрузить курс: $error')),
        data: (items) {
          final matches = items.where((course) => course.id == courseId);
          if (matches.isEmpty) return const Center(child: Text('Курс не найден'));
          final course = matches.first;
          final done = completed.valueOrNull ?? <String>{};
          final count = course.lessons.where((lesson) => done.contains(lesson.id)).length;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(course.title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(course.description),
              const SizedBox(height: 16),
              LinearProgressIndicator(value: course.lessons.isEmpty ? 0 : count / course.lessons.length),
              const SizedBox(height: 8),
              Text('Завершено $count из ${course.lessons.length} уроков'),
              const SizedBox(height: 20),
              for (var i = 0; i < course.lessons.length; i++)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title: Text(course.lessons[i].title),
                    subtitle: Text('${course.lessons[i].readingMinutes} мин. · ${course.lessons[i].summary}'),
                    trailing: Icon(done.contains(course.lessons[i].id) ? Icons.check_circle : Icons.chevron_right),
                    onTap: () => context.push('/lesson/${course.lessons[i].id}'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
