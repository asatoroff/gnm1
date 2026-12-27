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
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(libraryEntriesProvider);
    return SectionScaffold(
      title: 'Библиотека',
      description: 'Поиск по терминам и справочным материалам. Термины ГНМ описывают внутреннюю модель, а не установленные медицинские факты.',
      icon: Icons.menu_book_outlined,
      children: [
        TextField(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Поиск по библиотеке', border: OutlineInputBorder()),
          onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => context.push('/sources'),
            icon: const Icon(Icons.science_outlined),
            label: const Text('Научные источники и методики'),
          ),
        ),
        const SizedBox(height: 16),
        entries.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Text('Не удалось загрузить библиотеку: $error'),
          data: (items) {
            final filtered = items.where((item) =>
              item.title.toLowerCase().contains(_query) ||
              item.body.toLowerCase().contains(_query) ||
              item.category.toLowerCase().contains(_query)).toList();
            if (filtered.isEmpty) return const Padding(
              padding: EdgeInsets.all(20), child: Text('Ничего не найдено. Измените поисковый запрос.'),
            );
            return Column(children: [for (final item in filtered) _LibraryCard(entry: item)]);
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
    final isSaved = (ref.watch(bookmarksProvider).valueOrNull ?? {}).contains(entry.id);
    return Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ExpansionTile(
      title: Text(entry.title),
      subtitle: Text(entry.category),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Align(alignment: Alignment.centerLeft, child: Text(entry.body)),
        const SizedBox(height: 10),
        Align(alignment: Alignment.centerLeft, child: Text(entry.sourceNote, style: Theme.of(context).textTheme.bodySmall)),
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            tooltip: isSaved ? 'Убрать из избранного' : 'Сохранить',
            icon: Icon(isSaved ? Icons.bookmark_remove_outlined : Icons.bookmark_add_outlined),
            onPressed: () async {
              final db = await ref.read(appDatabaseProvider.future);
              await db.toggleBookmark(entry.id);
              ref.invalidate(bookmarksProvider);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Избранное обновлено')),
              );
            },
          ),
        ),
      ],
    ),
  );
  }
}
