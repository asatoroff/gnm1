import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('PSY2.0 Student'), actions: [
        IconButton(tooltip: 'Поиск', onPressed: () => context.push('/search'), icon: const Icon(Icons.search)),
        IconButton(tooltip: 'Сохранённое', onPressed: () => context.push('/saved'), icon: const Icon(Icons.bookmarks_outlined)),
        IconButton(tooltip: 'Настройки', onPressed: () => context.push('/settings'), icon: const Icon(Icons.settings_outlined)),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 32), children: [
        Text('Учебная среда будущего психолога', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text('Курсы, база знаний, учебные кейсы, тренировка консультативных навыков, дневник и подготовка к супервизии. Работает офлайн.', style: theme.textTheme.bodyLarge),
        const SizedBox(height: 20),
        Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [Icon(Icons.play_circle_outline), SizedBox(width: 8), Text('Ваш учебный маршрут')]),
          const SizedBox(height: 12),
          Text('От теории к осознанной практике', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text('Изучайте основы психологического консультирования и психофизиологии, знакомьтесь с публично описанной структурой PSY2.0, проверяйте понимание и отрабатывайте навыки на учебных сценариях.'),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: () => context.go('/learning'), icon: const Icon(Icons.arrow_forward), label: const Text('Открыть программу')),
        ]))),
        const SizedBox(height: 20),
        Text('Рабочее пространство', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        _HomeLink(icon: Icons.school_outlined, title: 'Обучение', subtitle: 'Курсы, модули, уроки и контрольные вопросы', onTap: () => context.go('/learning')),
        _HomeLink(icon: Icons.menu_book_outlined, title: 'База знаний', subtitle: 'Термины, понятия, источники и заметки', onTap: () => context.go('/library')),
        _HomeLink(icon: Icons.psychology_outlined, title: 'Практика и развитие', subtitle: 'Учебные кейсы, симулятор беседы, навыки и дневник', onTap: () => context.go('/practice')),
        _HomeLink(icon: Icons.groups_outlined, title: 'Супервизия', subtitle: 'Подготовка запроса и фиксация обратной связи', onTap: () => context.go('/practice')),
        _HomeLink(icon: Icons.science_outlined, title: 'Научные источники', subtitle: 'Методология, исследования и профессиональные рекомендации', onTap: () => context.push('/sources')),
        _HomeLink(icon: Icons.bookmarks_outlined, title: 'Сохранённое', subtitle: 'Избранное и личные заметки', onTap: () => context.push('/saved')),
        _HomeLink(icon: Icons.insights_outlined, title: 'Мой прогресс', subtitle: 'Результаты обучения и история занятий', onTap: () => context.go('/progress')),
        const SizedBox(height: 20),
        Card(color: theme.colorScheme.secondaryContainer, child: const Padding(padding: EdgeInsets.all(16), child: Text('Важно: PSY2.0 представлен здесь как учебный подход и набор авторских концепций и практик. Описание метода не подтверждает эффективность конкретных вмешательств. Приложение не ставит диагнозы и не заменяет медицинскую или психиатрическую помощь.'))),
      ]),
    );
  }
}
class _HomeLink extends StatelessWidget {
  const _HomeLink({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon; final String title, subtitle; final VoidCallback onTap;
  @override Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(leading: Icon(icon), title: Text(title), subtitle: Text(subtitle), trailing: const Icon(Icons.chevron_right), onTap: onTap));
}
