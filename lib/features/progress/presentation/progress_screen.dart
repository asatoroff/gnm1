import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    final theme = Theme.of(context);
    final attemptItems = attempts.valueOrNull ?? [];
    final noteItems = notes.valueOrNull ?? [];
    final bookmarkItems = bookmarks.valueOrNull ?? <String>{};

    return SectionScaffold(
      title: 'Мой прогресс',
      description: 'Личная статистика обучения и материалы. Все данные хранятся локально на устройстве.',
      icon: Icons.insights_outlined,
      children: [
        courses.when(
          loading: () => const LinearProgressIndicator(),
          error: (error, stack) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Не удалось загрузить прогресс: $error'),
            ),
          ),
          data: (items) {
            final total = items.fold<int>(0, (sum, course) => sum + course.lessons.length);
            final done = completed.valueOrNull?.length ?? 0;
            final ratio = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
            final percent = (ratio * 100).round();

            return Card(
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text('Обучение', style: theme.textTheme.titleLarge),
                        ),
                        Text('$percent%', style: theme.textTheme.headlineMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        )),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(value: ratio, minHeight: 10),
                    ),
                    const SizedBox(height: 10),
                    Text('Завершено уроков: $done из $total'),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text('Мои результаты', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 760 ? 4 : 2;
            return GridView.count(
              crossAxisCount: columns,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: columns == 4 ? 1.65 : 1.45,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _MetricCard(title: 'Тесты', count: attemptItems.length, icon: Icons.quiz_outlined),
                _MetricCard(title: 'Заметки', count: noteItems.length, icon: Icons.notes_outlined),
                _MetricCard(title: 'Избранное', count: bookmarkItems.length, icon: Icons.bookmarks_outlined),
                _MetricCard(
                  title: 'Средний результат',
                  count: _averageScore(attemptItems),
                  suffix: '%',
                  icon: Icons.track_changes_outlined,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.backup_outlined, color: theme.colorScheme.primary),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Резервная копия', style: theme.textTheme.titleLarge)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Сохраните прогресс, заметки, избранное и результаты тестов в JSON. '
                  'Файл можно перенести на другое устройство.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        final db = await ref.read(appDatabaseProvider.future);
                        await Clipboard.setData(ClipboardData(text: db.exportJson()));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('JSON скопирован. Сохраните его в файл.')),
                          );
                        }
                      },
                      icon: const Icon(Icons.copy_outlined),
                      label: const Text('Экспортировать'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _importBackup(context, ref),
                      icon: const Icon(Icons.restore),
                      label: const Text('Импортировать'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        _SectionHeading(title: 'Последние тесты', count: attemptItems.length),
        if (attemptItems.isEmpty)
          const _EmptyState(
            icon: Icons.quiz_outlined,
            title: 'Пока нет результатов',
            message: 'После прохождения тестов здесь появится история попыток.',
          )
        else
          Card(
            child: Column(
              children: [
                for (final attempt in attemptItems.take(8))
                  ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.fact_check_outlined)),
                    title: Text('${attempt['score']} из ${attempt['total']}'),
                    subtitle: Text(attempt['quiz_id'] as String),
                    trailing: const Icon(Icons.check_circle_outline),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 20),
        _SectionHeading(title: 'Последние заметки', count: noteItems.length),
        if (noteItems.isEmpty)
          const _EmptyState(
            icon: Icons.note_alt_outlined,
            title: 'Заметок пока нет',
            message: 'Сохраняйте конспекты и учебные разборы, чтобы быстро вернуться к ним.',
          )
        else
          Card(
            child: Column(
              children: [
                for (final note in noteItems.take(8))
                  ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.sticky_note_2_outlined)),
                    title: Text(note['body'] as String, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(note['content_id'] as String),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  int _averageScore(List<Map<String, dynamic>> attempts) {
    if (attempts.isEmpty) return 0;
    var earned = 0;
    var possible = 0;
    for (final attempt in attempts) {
      earned += (attempt['score'] as num?)?.toInt() ?? 0;
      possible += (attempt['total'] as num?)?.toInt() ?? 0;
    }
    return possible == 0 ? 0 : (earned / possible * 100).round();
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.count,
    required this.icon,
    this.suffix = '',
  });

  final String title;
  final int count;
  final IconData icon;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            Text(
              '$count$suffix',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(title, style: theme.textTheme.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        Text('$count', style: Theme.of(context).textTheme.labelLarge),
      ],
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 32, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(message, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
  final controller = TextEditingController();
  final source = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Импорт резервной копии'),
      content: SizedBox(
        width: 520,
        child: TextField(
          controller: controller,
          minLines: 5,
          maxLines: 12,
          decoration: const InputDecoration(
            hintText: 'Вставьте JSON из ранее экспортированной копии',
            border: OutlineInputBorder(),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
        FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Восстановить')),
      ],
    ),
  );
  controller.dispose();
  if (source == null || source.trim().isEmpty) return;
  try {
    final db = await ref.read(appDatabaseProvider.future);
    await db.importJson(source);
    ref
      ..invalidate(completedLessonsProvider)
      ..invalidate(bookmarksProvider)
      ..invalidate(notesProvider)
      ..invalidate(quizAttemptsProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Данные восстановлены')),
      );
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось импортировать копию: $error')),
      );
    }
  }
}
