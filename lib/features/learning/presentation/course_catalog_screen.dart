import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gnm_navigator/app/providers.dart';
import 'package:gnm_navigator/shared/presentation/section_scaffold.dart';

class CourseCatalogScreen extends ConsumerWidget {
  const CourseCatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesProvider);
    return SectionScaffold(
      title: 'Обучение',
      description: 'Последовательная программа: курсы, уроки и проверка усвоения материала.',
      icon: Icons.school_outlined,
      children: [
        courses.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Text('Не удалось загрузить курсы: $error'),
          data: (items) => Column(children: [
            for (final course in items)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(course.title),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('${course.description}\n${course.lessons.length} уроков · ${course.level}'),
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/course/${course.id}'),
                ),
              ),
          ]),
        ),
      ],
    );
  }
}
