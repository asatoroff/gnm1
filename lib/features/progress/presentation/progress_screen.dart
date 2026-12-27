import 'package:flutter/material.dart';
import 'package:gnm_navigator/shared/presentation/section_scaffold.dart';

/// Learning progress overview.
class ProgressScreen extends StatelessWidget {
  /// Creates the progress screen.
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) => const SectionScaffold(
    title: 'Мой прогресс',
    description: 'Здесь будут собираться результаты курсов, история тестов, заметки и материалы для повторения.',
    icon: Icons.insights_outlined,
    children: [
      _ProgressPlaceholder(title: 'Завершённые уроки'),
      _ProgressPlaceholder(title: 'Результаты тестов'),
      _ProgressPlaceholder(title: 'Материалы для повторения'),
    ],
  );
}

class _ProgressPlaceholder extends StatelessWidget {
  const _ProgressPlaceholder({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(title: Text(title), subtitle: const Text('Пока нет данных')),
  );
}
