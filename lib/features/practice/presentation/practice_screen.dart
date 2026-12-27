import 'package:flutter/material.dart';
import 'package:gnm_navigator/shared/presentation/section_scaffold.dart';

/// Educational practice area. It does not provide medical treatment.
class PracticeScreen extends StatelessWidget {
  /// Creates the practice screen.
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) => const SectionScaffold(
    title: 'Практикум',
    description: 'Упражнения для закрепления терминов, анализа учебных примеров и проверки понимания. '
        'Здесь не будет лечебных протоколов или рекомендаций отменять медицинскую помощь.',
    icon: Icons.assignment_outlined,
    children: [
      _PracticeCard(title: 'Разбор терминов', subtitle: 'Различайте термин, гипотезу и установленный факт.', icon: Icons.spellcheck),
      _PracticeCard(title: 'Проверка источника', subtitle: 'Оцените качество публикации и силу доказательств.', icon: Icons.source_outlined),
      _PracticeCard(title: 'Анализ учебного сценария', subtitle: 'Отделите наблюдаемые данные от предположений.', icon: Icons.fact_check_outlined),
    ],
  );
}

class _PracticeCard extends StatelessWidget {
  const _PracticeCard({required this.title, required this.subtitle, required this.icon});
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.lock_outline),
    ),
  );
}
