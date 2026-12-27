import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Landing page with entry points into the learning platform.
class HomeScreen extends StatelessWidget {
  /// Creates the home screen.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('GNM Navigator'),
        actions: [
          IconButton(
            tooltip: 'Поиск',
            onPressed: () => context.push('/search'),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: 'Сохранённое',
            onPressed: () => context.push('/saved'),
            icon: const Icon(Icons.bookmarks_outlined),
          ),
          IconButton(
            tooltip: 'Настройки',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text('Обучение без догадок',
            style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            'Изучайте концепцию ГНМ как предмет истории идей и критического анализа. '
            'Медицинские утверждения сверяются с научными источниками.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [Icon(Icons.play_circle_outline), SizedBox(width: 8), Text('Начните здесь')]),
                  const SizedBox(height: 12),
                  Text('Введение в образовательную программу', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  const Text(
                    'Разберитесь, что именно утверждает концепция, как оценивать источники '
                    'и где проходят границы между исторической моделью и медицинскими знаниями.',
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => context.go('/learning'),
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Перейти к обучению'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Разделы платформы', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          _HomeLink(icon: Icons.school_outlined, title: 'Обучение',
            subtitle: 'Курсы, модули и контрольные вопросы', onTap: () => context.go('/learning')),
          _HomeLink(icon: Icons.science_outlined, title: 'Научные источники',
            subtitle: 'Методики и рекомендации по оценке исследований', onTap: () => context.push('/sources')),
          _HomeLink(icon: Icons.menu_book_outlined, title: 'Библиотека',
            subtitle: 'Статьи, термины и источники', onTap: () => context.go('/library')),
          _HomeLink(icon: Icons.assignment_outlined, title: 'Практикум',
            subtitle: 'Учебные упражнения и заметки', onTap: () => context.go('/practice')),
          _HomeLink(icon: Icons.bookmarks_outlined, title: 'Сохранённое',
            subtitle: 'Избранное и личные заметки', onTap: () => context.push('/saved')),
          _HomeLink(icon: Icons.insights_outlined, title: 'Мой прогресс',
            subtitle: 'Результаты и история обучения', onTap: () => context.go('/progress')),
          const SizedBox(height: 20),
          Card(
            color: theme.colorScheme.secondaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Важно: ГНМ не является научно подтверждённой системой диагностики или лечения. '
                'Приложение не заменяет врача и не предназначено для принятия медицинских решений.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeLink extends StatelessWidget {
  const _HomeLink({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}
