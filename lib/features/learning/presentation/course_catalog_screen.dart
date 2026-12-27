import 'package:flutter/material.dart';
import 'package:gnm_navigator/shared/presentation/section_scaffold.dart';

/// Course catalogue entry point.
class CourseCatalogScreen extends StatelessWidget {
  /// Creates the course catalogue.
  const CourseCatalogScreen({super.key});

  static const _courses = <({String title, String subtitle, String level})>[
    (title: 'Введение в ГНМ', subtitle: 'История, происхождение и границы концепции', level: 'Начальный'),
    (title: 'Терминология и базовые понятия', subtitle: 'Словарь терминов и логика внутренних моделей', level: 'Начальный'),
    (title: 'Пять биологических законов', subtitle: 'Разбор утверждений концепции и их источников', level: 'Средний'),
    (title: 'Фазы и циклы в модели ГНМ', subtitle: 'Историческое описание терминов и критический разбор', level: 'Средний'),
    (title: 'Критическая оценка медицинских утверждений', subtitle: 'Доказательность, исследования и проверка источников', level: 'Продвинутый'),
  ];

  @override
  Widget build(BuildContext context) => SectionScaffold(
    title: 'Обучение',
    description: 'Последовательная программа с модулями, уроками и проверкой усвоения материала.',
    icon: Icons.school_outlined,
    children: [
      for (final course in _courses)
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            title: Text(course.title),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(course.subtitle),
            ),
            trailing: Chip(label: Text(course.level)),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Курс "' + course.title + '" будет добавлен в следующем этапе разработки.')),
            ),
          ),
        ),
    ],
  );
}
