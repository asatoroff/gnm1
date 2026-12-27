import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gnm_navigator/app/providers.dart';
import 'package:gnm_navigator/data/content_repository.dart';
import 'package:gnm_navigator/shared/presentation/section_scaffold.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _category = 'Все';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(libraryEntriesProvider);
    final theme = Theme.of(context);

    return SectionScaffold(
      title: 'Библиотека',
      description: 'Краткие справочные материалы и термины. Модели ГНМ представлены как предмет изучения, а не как подтверждённые медицинские факты.',
      icon: Icons.menu_book_outlined,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: 'Найти термин или тему',
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Очистить поиск',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: Icon(Icons.science_outlined, color: theme.colorScheme.primary),
            title: const Text('Научные источники и методики'),
            subtitle: const Text('Проверка утверждений, исследования и качество доказательств'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/sources'),
          ),
        ),
        const SizedBox(height: 16),
        entries.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stack) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Не удалось загрузить библиотеку: $error'),
            ),
          ),
          data: (items) {
            final categories = <String>[
              'Все',
              ...items.map((item) => item.category).toSet().toList()..sort(),
            ];
            final filtered = items.where((item) {
              final matchesCategory = _category == 'Все' || item.category == _category;
              final searchable = '${item.title} ${item.body} ${item.category} ${item.sourceNote}'.toLowerCase();
              return matchesCategory && searchable.contains(_query);
            }).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Материалы · ${filtered.length}',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final category in categories)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: _category == category,
                            onSelected: (_) => setState(() => _category = category),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(Icons.search_off, size: 36, color: theme.colorScheme.onSurfaceVariant),
                          const SizedBox(height: 8),
                          Text('Материалы не найдены', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          const Text('Измените запрос или выберите другую категорию.'),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () => setState(() {
                              _category = 'Все';
                              _query = '';
                              _searchController.clear();
                            }),
                            child: const Text('Сбросить фильтры'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (final item in filtered) _LibraryCard(entry: item),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _LibraryCard extends ConsumerWidget {
  const _LibraryCard({required this.entry});

  final LibraryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isSaved = (ref.watch(bookmarksProvider).valueOrNull ?? {}).contains(entry.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Icon(Icons.article_outlined, color: theme.colorScheme.onSecondaryContainer),
        ),
        title: Text(entry.title, style: theme.textTheme.titleMedium),
        subtitle: Text(entry.category),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          const Divider(),
          Align(
            alignment: Alignment.centerLeft,
            child: SelectableText(entry.body, style: theme.textTheme.bodyLarge),
          ),
          if (entry.sourceNote.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(entry.sourceNote, style: theme.textTheme.bodySmall),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: () async {
                final db = await ref.read(appDatabaseProvider.future);
                await db.toggleBookmark(entry.id);
                ref.invalidate(bookmarksProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isSaved ? 'Удалено из избранного' : 'Добавлено в избранное')),
                  );
                }
              },
              icon: Icon(isSaved ? Icons.bookmark_remove_outlined : Icons.bookmark_add_outlined),
              label: Text(isSaved ? 'Убрать из избранного' : 'В избранное'),
            ),
          ),
        ],
      ),
    );
  }
}
