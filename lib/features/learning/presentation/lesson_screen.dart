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
    final isBookmarked = (bookmarks.valueOrNull ?? <String>{}).contains(lessonId);
    final isDone = (completed.valueOrNull ?? <String>{}).contains(lessonId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Материал урока'),
        actions: [
          IconButton(
            tooltip: isBookmarked ? 'Убрать из избранного' : 'Сохранить в избранное',
            icon: Icon(isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
            onPressed: () async {
              final db = await ref.read(appDatabaseProvider.future);
              await db.toggleBookmark(lessonId);
              ref.invalidate(bookmarksProvider);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: courses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Не удалось загрузить урок: $error')),
        data: (items) {
          final lessons = items.expand((course) => course.lessons)
              .where((lesson) => lesson.id == lessonId);
          if (lessons.isEmpty) {
            return const Center(child: Text('Урок не найден'));
          }
          final lesson = lessons.first;
          return LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 760;
              return ListView(
                padding: EdgeInsets.fromLTRB(wide ? 32 : 20, 20, wide ? 32 : 20, 36),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Chip(
                                avatar: const Icon(Icons.menu_book_outlined, size: 18),
                                label: Text('${lesson.readingMinutes} минут чтения'),
                              ),
                              if (isDone)
                                const Chip(
                                  avatar: Icon(Icons.check_circle_outline, size: 18),
                                  label: Text('Завершён'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            lesson.title,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            lesson.summary,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: SelectableText(
                                lesson.body,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  height: 1.7,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          OutlinedButton.icon(
                            onPressed: () => _addNote(context, ref),
                            icon: const Icon(Icons.note_add_outlined),
                            label: const Text('Добавить личную заметку'),
                          ),
                          if (lesson.quiz != null && lesson.quiz!.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            FilledButton.icon(
                              onPressed: () => context.push('/quiz/$lessonId'),
                              icon: const Icon(Icons.quiz_outlined),
                              label: const Text('Проверить знания'),
                            ),
                          ],
                          const SizedBox(height: 10),
                          FilledButton.tonalIcon(
                            onPressed: () async {
                              final db = await ref.read(appDatabaseProvider.future);
                              await db.setLessonCompleted(lessonId, !isDone);
                              ref.invalidate(completedLessonsProvider);
                            },
                            icon: Icon(isDone ? Icons.undo_rounded : Icons.check_rounded),
                            label: Text(
                              isDone ? 'Вернуть в план обучения' : 'Отметить урок завершённым',
                            ),
                          ),
                        ],
                      ),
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

  Future<void> _addNote(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final body = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Заметка к уроку'),
        content: SizedBox(
          width: 520,
          child: TextField(
            controller: controller,
            autofocus: true,
            minLines: 3,
            maxLines: 7,
            decoration: const InputDecoration(
              hintText: 'Ваши мысли, вопросы и выводы',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (body == null || body.isEmpty) return;
    final db = await ref.read(appDatabaseProvider.future);
    await db.saveNote(lessonId, body);
    ref.invalidate(notesProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заметка сохранена')),
      );
    }
  }
}
