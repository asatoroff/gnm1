import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gnm_navigator/app/providers.dart';

class LessonScreen extends ConsumerWidget {
  const LessonScreen({required this.lessonId, super.key});
  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesProvider);
    final completed = ref.watch(completedLessonsProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Урок'),
        actions: [
          IconButton(
            tooltip: 'Сохранить в избранное',
            icon: Icon((bookmarks.valueOrNull ?? {}).contains(lessonId) ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () async {
              final db = await ref.read(appDatabaseProvider.future);
              await db.toggleBookmark(lessonId);
              ref.invalidate(bookmarksProvider);
            },
          ),
        ],
      ),
      body: courses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Ошибка загрузки: $error')),
        data: (items) {
          final lessons = items.expand((course) => course.lessons).where((lesson) => lesson.id == lessonId);
          if (lessons.isEmpty) return const Center(child: Text('Урок не найден'));
          final lesson = lessons.first;
          final isDone = (completed.valueOrNull ?? {}).contains(lessonId);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(lesson.title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text('${lesson.readingMinutes} минут чтения', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 16),
              Text(lesson.summary, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 20),
              SelectableText(lesson.body, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55)),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _addNote(context, ref),
                icon: const Icon(Icons.note_add_outlined),
                label: const Text('Добавить заметку к уроку'),
              ),
              if (lesson.quiz != null && lesson.quiz!.isNotEmpty) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => context.push('/quiz/$lessonId'),
                  icon: const Icon(Icons.quiz_outlined),
                  label: const Text('Проверить знания'),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () async {
                  final db = await ref.read(appDatabaseProvider.future);
                  await db.setLessonCompleted(lessonId, !isDone);
                  ref.invalidate(completedLessonsProvider);
                },
                icon: Icon(isDone ? Icons.undo : Icons.check),
                label: Text(isDone ? 'Отметить незавершённым' : 'Отметить урок завершённым'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addNote(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final body = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Заметка к уроку'),
        content: TextField(controller: controller, autofocus: true, minLines: 3, maxLines: 7,
          decoration: const InputDecoration(hintText: 'Ваши мысли и выводы')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Сохранить')),
        ],
      ),
    );
    controller.dispose();
    if (body == null || body.isEmpty) return;
    final db = await ref.read(appDatabaseProvider.future);
    await db.saveNote(lessonId, body);
    ref.invalidate(notesProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Заметка сохранена')));
    }
  }
}
