import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gnm_navigator/app/providers.dart';
import 'package:gnm_navigator/data/content_repository.dart';
import 'package:url_launcher/url_launcher.dart';

class SourcesScreen extends ConsumerStatefulWidget {
  const SourcesScreen({super.key});

  @override
  ConsumerState<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends ConsumerState<SourcesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final sources = ref.watch(sourcesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Научные источники')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Подборка методических ресурсов для оценки медицинских утверждений и качества исследований. '
            'Наличие источника в каталоге не означает, что он подтверждает ГНМ.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Название, организация или тема',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
          ),
          const SizedBox(height: 12),
          sources.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Text('Не удалось загрузить источники: $error'),
            data: (items) {
              final filtered = items.where((source) =>
                '${source.title} ${source.organization} ${source.category} ${source.description}'
                    .toLowerCase().contains(_query)).toList();
              if (filtered.isEmpty) return const Padding(
                padding: EdgeInsets.all(20),
                child: Text('По вашему запросу ничего не найдено.'),
              );
              return Column(
                children: [
                  for (final source in filtered) _SourceCard(source: source),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.source});
  final ReferenceSource source;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(source.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(source.organization, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Text(source.description),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(source.category)),
              Chip(label: Text(source.language)),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () async {
                final uri = Uri.tryParse(source.url);
                if (uri == null || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Не удалось открыть ссылку.')),
                  );
                }
              },
              icon: const Icon(Icons.open_in_new),
              label: const Text('Открыть источник'),
            ),
          ),
        ],
      ),
    ),
  );
}
