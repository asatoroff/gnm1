import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gnm_navigator/app/providers.dart';
import 'package:gnm_navigator/shared/presentation/section_scaffold.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesProvider);
    final completed = ref.watch(completedLessonsProvider);
    final attempts = ref.watch(quizAttemptsProvider);
    final notes = ref.watch(notesProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    return SectionScaffold(
      title: 'Мой прогресс',
      description: 'Результаты и личные материалы сохраняются локально на устройстве.',
      icon: Icons.insights_outlined,
      children: [
        courses.when(
          loading: () => const LinearProgressIndicator(),
          error: (error, stack) => Text('Ошибка: $error'),
          data: (items) {
            final total = items.fold<int>(0, (sum, course) => sum + course.lessons.length);
            final done = completed.valueOrNull?.length ?? 0;
            return Card(child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Учебный прогресс', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                LinearProgressIndicator(value: total == 0 ? 0 : done / total),
                const SizedBox(height: 8),
                Text('Завершено уроков: $done из $total'),
              ]),
            ));
          },
        ),
        const SizedBox(height: 8),
        _CountCard(title: 'Пройдено тестов', count: attempts.valueOrNull?.length ?? 0, icon: Icons.quiz_outlined),
        _CountCard(title: 'Сохранено заметок', count: notes.valueOrNull?.length ?? 0, icon: Icons.notes),
        _CountCard(title: 'В избранном', count: bookmarks.valueOrNull?.length ?? 0, icon: Icons.bookmarks_outlined),
        const SizedBox(height: 16),
        Text('Последние результаты', style: Theme.of(context).textTheme.titleLarge),
        if (attempts.valueOrNull?.isEmpty ?? true)
          const ListTile(title: Text('Пока нет завершённых тестов'))
        else
          for (final attempt in attempts.valueOrNull!.take(10))
            ListTile(
              leading: const Icon(Icons.fact_check_outlined),
              title: Text('${attempt['score']} из ${attempt['total']}'),
              subtitle: Text(attempt['quiz_id'] as String),
            ),
        const SizedBox(height: 16),
        Text('Последние заметки', style: Theme.of(context).textTheme.titleLarge),
        if (notes.valueOrNull?.isEmpty ?? true)
          const ListTile(title: Text('Пока нет заметок'))
        else
          for (final note in notes.valueOrNull!.take(10))
            ListTile(
              leading: const Icon(Icons.note_alt_outlined),
              title: Text(note['body'] as String, maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Text(note['content_id'] as String),
            ),
      ],
    );
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({required this.title, required this.count, required this.icon});
  final String title;
  final int count;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(leading: Icon(icon), title: Text(title), trailing: Text('$count')),
  );
}
