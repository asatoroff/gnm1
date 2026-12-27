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
    final completed = ref.watch(completedLessonsProvider).valueOrNull ?? <String>{};
    return SectionScaffold(
      title: 'Обучение',
      description: 'Выбирайте учебный маршрут, проходите уроки и отслеживайте освоение материала.',
      icon: Icons.school_outlined,
      children: [
        courses.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Text('Не удалось загрузить курсы: $error'),
          data: (items) => LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900 ? 2 : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisExtent: 178,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final course = items[index];
                  final done = course.lessons.where(
                    (lesson) => completed.contains(lesson.id),
                  ).length;
                  final total = course.lessons.length;
                  final progress = total == 0 ? 0.0 : done / total;
                  final isResearch = course.id == 'gnm_research';
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => context.push('/course/${course.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    isResearch ? Icons.biotech_outlined : Icons.menu_book_outlined,
                                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                                  ),
                                ),
                                const Spacer(),
                                if (isResearch)
                                  const Chip(
                                    visualDensity: VisualDensity.compact,
                                    label: Text('Исследовательский'),
                                  )
                                else
                                  Text(
                                    course.level,
                                    style: Theme.of(context).textTheme.labelMedium,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              course.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(value: progress, minHeight: 6),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text('$done/$total'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
