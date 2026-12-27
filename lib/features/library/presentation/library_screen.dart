import 'package:flutter/material.dart';
import 'package:gnm_navigator/shared/presentation/section_scaffold.dart';

/// Knowledge library entry point.
class LibraryScreen extends StatelessWidget {
  /// Creates the library screen.
  const LibraryScreen({super.key});

  static const _sections = <({IconData icon, String title, String subtitle})>[
    (icon: Icons.translate, title: 'Терминологический словарь', subtitle: 'Определения и контекст использования терминов'),
    (icon: Icons.history_edu, title: 'История концепции', subtitle: 'Исторические сведения и первоисточники'),
    (icon: Icons.biotech_outlined, title: 'Анатомия и физиология', subtitle: 'Современные медицинские справочные материалы'),
    (icon: Icons.fact_check_outlined, title: 'Научная оценка утверждений', subtitle: 'Что подтверждено, не подтверждено или неизвестно'),
    (icon: Icons.menu_book_outlined, title: 'Источники и публикации', subtitle: 'Библиография и ссылки на исследования'),
  ];

  @override
  Widget build(BuildContext context) => SectionScaffold(
    title: 'Библиотека',
    description: 'Справочные материалы с указанием происхождения утверждений, даты проверки и источников.',
    icon: Icons.menu_book_outlined,
    children: [
      for (final section in _sections)
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Icon(section.icon),
            title: Text(section.title),
            subtitle: Text(section.subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Раздел "' + section.title + '" наполняется.')),
            ),
          ),
        ),
    ],
  );
}
