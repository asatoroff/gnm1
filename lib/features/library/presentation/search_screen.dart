import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gnm_navigator/app/providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final courses = ref.watch(coursesProvider);
    final library = ref.watch(libraryEntriesProvider);
    final sources = ref.watch(sourcesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Поиск по приложению')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            autofocus: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Уроки, термины и справочные статьи',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
          ),
          const SizedBox(height: 16),
          if (_query.isEmpty)
            const Text('Введите слово или фразу для поиска по офлайн-материалам.'),
          courses.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, stack) => Text('Ошибка поиска курсов: $error'),
            data: (items) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final course in items)
                  for (final lesson in course.lessons)
                    if (_query.isNotEmpty &&
                        ('${lesson.title} ${lesson.summary} ${lesson.body}'.toLowerCase().contains(_query)))
                      ListTile(
                        leading: const Icon(Icons.menu_book_outlined),
                        title: Text(lesson.title),
                        subtitle: Text('Урок · ${course.title}'),
                        onTap: () => context.push('/lesson/${lesson.id}'),
                      ),
              ],
            ),
          ),
          library.when(
            loading: () => const SizedBox.shrink(),
            error: (error, stack) => Text('Ошибка поиска библиотеки: $error'),
            data: (items) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final entry in items)
                  if (_query.isNotEmpty &&
                      ('${entry.title} ${entry.category} ${entry.body}'.toLowerCase().contains(_query)))
                    Card(
                      child: ExpansionTile(
                        leading: const Icon(Icons.article_outlined),
                        title: Text(entry.title),
                        subtitle: Text(entry.category),
                        childrenPadding: const EdgeInsets.all(16),
                        children: [Text(entry.body), const SizedBox(height: 8), Text(entry.sourceNote)],
                      ),
                    ),
              ],
            ),
          ),
          sources.when(
            loading: () => const SizedBox.shrink(),
            error: (error, stack) => Text('Ошибка поиска источников: $error'),
            data: (items) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final source in items)
                  if (_query.isNotEmpty &&
                      ('${source.title} ${source.organization} ${source.category} ${source.description}'
                          .toLowerCase().contains(_query)))
                    ListTile(
                      leading: const Icon(Icons.science_outlined),
                      title: Text(source.title),
                      subtitle: Text('Источник · ${source.organization}'),
                      onTap: () => context.push('/sources'),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
