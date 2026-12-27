import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gnm_navigator/app/providers.dart';

class SavedItemsScreen extends ConsumerStatefulWidget {
  const SavedItemsScreen({super.key});

  @override
  ConsumerState<SavedItemsScreen> createState() => _SavedItemsScreenState();
}

class _SavedItemsScreenState extends ConsumerState<SavedItemsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(notesProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final courses = ref.watch(coursesProvider);
    final library = ref.watch(libraryEntriesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Сохранённое'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Избранное', icon: Icon(Icons.bookmarks_outlined)),
            Tab(text: 'Заметки', icon: Icon(Icons.notes_outlined)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          bookmarks.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Ошибка загрузки: $error')),
            data: (rawIds) {
              final ids = rawIds as Set<String>;
              if (ids.isEmpty) return const _EmptyState(
                icon: Icons.bookmark_border,
                title: 'Пока ничего не сохранено',
                subtitle: 'Добавляйте уроки и статьи в избранное, чтобы быстро к ним возвращаться.',
              );
              final lessonMap = <String, String>{};
              for (final course in courses.valueOrNull ?? []) {
                for (final lesson in course.lessons) {
                  lessonMap[lesson.id] = lesson.title;
                }
              }
              final entryById = {
                for (final entry in library.valueOrNull ?? []) entry.id: entry,
              };
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final id in ids)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.bookmark),
                        title: Text(lessonMap[id] ?? entryById[id]?.title ?? id),
                        subtitle: Text(lessonMap.containsKey(id) ? 'Урок' : 'Материал библиотеки'),
                        trailing: IconButton(
                          tooltip: 'Убрать из избранного',
                          icon: const Icon(Icons.bookmark_remove_outlined),
                          onPressed: () async {
                            final db = await ref.read(appDatabaseProvider.future);
                            await db.toggleBookmark(id);
                            ref.invalidate(bookmarksProvider);
                          },
                        ),
                        onTap: lessonMap.containsKey(id)
                            ? () => context.push('/lesson/$id')
                            : entryById.containsKey(id)
                                ? () => showDialog<void>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(entryById[id]!.title),
                                      content: SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(entryById[id]!.body),
                                            const SizedBox(height: 12),
                                            Text(entryById[id]!.sourceNote,
                                              style: Theme.of(context).textTheme.bodySmall),
                                          ],
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text('Закрыть'),
                                        ),
                                      ],
                                    ),
                                  )
                                : null,
                      ),
                    ),
                ],
              );
            },
          ),
          notes.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Ошибка загрузки: $error')),
            data: (rawItems) {
              final items = rawItems as List<Map<String, Object?>>;
              if (items.isEmpty) return const _EmptyState(
                icon: Icons.note_alt_outlined,
                title: 'Заметок пока нет',
                subtitle: 'Создавайте заметки к урокам и сохраняйте ответы из практикума.',
              );
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final note in items)
                    Card(
                      child: ListTile(
                        title: Text(note['body'] as String, maxLines: 4, overflow: TextOverflow.ellipsis),
                        subtitle: Text(note['content_id'] as String),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (action) {
                            if (action == 'edit') _editNote(context, note);
                            if (action == 'delete') _deleteNote(context, note);
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'edit', child: Text('Редактировать')),
                            PopupMenuItem(value: 'delete', child: Text('Удалить')),
                          ],
                        ),
                        onTap: () => _editNote(context, note),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _editNote(BuildContext context, Map<String, Object?> note) async {
    final controller = TextEditingController(text: note['body'] as String);
    final body = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактировать заметку'),
        content: SizedBox(
          width: 520,
          child: TextField(
            controller: controller,
            autofocus: true,
            minLines: 4,
            maxLines: 10,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Сохранить')),
        ],
      ),
    );
    controller.dispose();
    if (body == null || body.isEmpty) return;
    final db = await ref.read(appDatabaseProvider.future);
    await db.updateNote(note['id'] as int, body);
    ref.invalidate(notesProvider);
  }

  Future<void> _deleteNote(BuildContext context, Map<String, Object?> note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить заметку?'),
        content: const Text('Это действие нельзя отменить.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final db = await ref.read(appDatabaseProvider.future);
    await db.deleteNote(note['id'] as int);
    ref.invalidate(notesProvider);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(subtitle, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
