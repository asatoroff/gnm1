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
      appBar: AppBar(title: const Text('Программа курса')),
      body: courses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Не удалось загрузить курс: $error')),
        data: (items) {
          final matches = items.where((course) => course.id == courseId);
          if (matches.isEmpty) return const Center(child: Text('Курс не найден'));
          final course = matches.first;
          final done = completed.valueOrNull ?? <String>{};
          final count = course.lessons.where((lesson) => done.contains(lesson.id)).length;
          final total = course.lessons.length;
          final isResearch = course.id == 'gnm_research';
          return LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 760;
              return ListView(
                padding: EdgeInsets.fromLTRB(wide ? 32 : 20, 20, wide ? 32 : 20, 32),
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1040),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    isResearch ? Icons.biotech_outlined : Icons.school_outlined,
                                    size: 28,
                                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    isResearch ? 'ИССЛЕДОВАТЕЛЬСКИЙ КУРС' : course.level.toUpperCase(),
                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                course.title,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                course.description,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(height: 18),
                              LinearProgressIndicator(
                                value: total == 0 ? 0 : count / total,
                                minHeight: 7,
                                backgroundColor: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.16),
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Завершено $count из $total уроков',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text('Содержание курса', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 12),
                        for (var i = 0; i < course.lessons.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                                leading: CircleAvatar(
                                  backgroundColor: done.contains(course.lessons[i].id)
                                      ? Theme.of(context).colorScheme.primaryContainer
                                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                                  child: done.contains(course.lessons[i].id)
                                      ? const Icon(Icons.check_rounded)
                                      : Text('${i + 1}'),
                                ),
                                title: Text(course.lessons[i].title),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    '${course.lessons[i].readingMinutes} мин. · ${course.lessons[i].summary}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => context.push('/lesson/${course.lessons[i].id}'),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
