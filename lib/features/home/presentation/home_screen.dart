import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gnm_navigator/app/providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final courses = ref.watch(coursesProvider);
    final completed = ref.watch(completedLessonsProvider).valueOrNull ?? <String>{};
    final attempts = ref.watch(quizAttemptsProvider).valueOrNull ?? [];
    final bookmarks = ref.watch(bookmarksProvider).valueOrNull ?? <String>{};
    final notes = ref.watch(notesProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('PSY2.0 Student'),
        actions: [
          IconButton(
            tooltip: 'Поиск',
            onPressed: () => context.push('/search'),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: 'Настройки',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          return ListView(
            padding: EdgeInsets.fromLTRB(wide ? 32 : 20, 20, wide ? 32 : 20, 36),
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ваше пространство\nдля обучения психологии',
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Text(
                        'Курсы, исследовательские материалы и практические упражнения. '
                        'Работает офлайн, сохраняет ваш учебный прогресс на устройстве.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    courses.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (error, stack) => Text('Не удалось загрузить курсы: $error'),
                      data: (items) {
                        final total = items.fold<int>(
                          0,
                          (sum, course) => sum + course.lessons.length,
                        );
                        final done = completed.length.clamp(0, total);
                        dynamic nextCourse;
                        dynamic nextLesson;
                        for (final course in items) {
                          final pending = course.lessons.where(
                            (lesson) => !completed.contains(lesson.id),
                          );
                          if (pending.isNotEmpty) {
                            nextCourse = course;
                            nextLesson = pending.first;
                            break;
                          }
                        }
                        if (nextCourse == null && items.isNotEmpty) {
                          nextCourse = items.first;
                          if (nextCourse.lessons.isNotEmpty) {
                            nextLesson = nextCourse.lessons.first;
                          }
                        }
                        return _ContinueCard(
                          completed: done,
                          total: total,
                          lessonTitle: nextLesson?.title as String?,
                          courseTitle: nextCourse?.title as String?,
                          onTap: nextLesson == null
                              ? () => context.go('/learning')
                              : () => context.push('/lesson/${nextLesson.id}'),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    GridView.count(
                      crossAxisCount: wide ? 4 : 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: wide ? 1.75 : 1.45,
                      children: [
                        _MetricTile(
                          label: 'Уроки',
                          value: '${completed.length}',
                          icon: Icons.menu_book_outlined,
                        ),
                        _MetricTile(
                          label: 'Тесты',
                          value: '${attempts.length}',
                          icon: Icons.quiz_outlined,
                        ),
                        _MetricTile(
                          label: 'Заметки',
                          value: '${notes.length}',
                          icon: Icons.sticky_note_2_outlined,
                        ),
                        _MetricTile(
                          label: 'Избранное',
                          value: '${bookmarks.length}',
                          icon: Icons.bookmark_border_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text('Разделы приложения', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: wide ? 3 : 1,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: wide ? 2.25 : 3.2,
                      children: [
                        _SectionTile(
                          icon: Icons.school_outlined,
                          title: 'Обучение',
                          subtitle: 'Курсы, уроки и проверка знаний',
                          onTap: () => context.go('/learning'),
                        ),
                        _SectionTile(
                          icon: Icons.menu_book_outlined,
                          title: 'Библиотека',
                          subtitle: 'Понятия, термины и источники',
                          onTap: () => context.go('/library'),
                        ),
                        _SectionTile(
                          icon: Icons.psychology_outlined,
                          title: 'Практикум',
                          subtitle: 'Кейсы, симулятор и дневник',
                          onTap: () => context.go('/practice'),
                        ),
                        _SectionTile(
                          icon: Icons.science_outlined,
                          title: 'Научные источники',
                          subtitle: 'Исследования и методология',
                          onTap: () => context.push('/sources'),
                        ),
                        _SectionTile(
                          icon: Icons.bookmarks_outlined,
                          title: 'Сохранённое',
                          subtitle: 'Избранное и личные заметки',
                          onTap: () => context.push('/saved'),
                        ),
                        _SectionTile(
                          icon: Icons.insights_outlined,
                          title: 'Мой прогресс',
                          subtitle: 'Результаты и резервная копия',
                          onTap: () => context.go('/progress'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Card(
                      color: scheme.surfaceContainerLow,
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Учебные материалы не заменяют медицинскую или психиатрическую помощь. '
                                'Авторские модели и их утверждения рассматриваются отдельно от научно подтверждённых данных.',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.completed,
    required this.total,
    required this.lessonTitle,
    required this.courseTitle,
    required this.onTap,
  });

  final int completed;
  final int total;
  final String? lessonTitle;
  final String? courseTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = total == 0 ? 0.0 : completed / total;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.play_circle_outline, color: scheme.onPrimaryContainer),
                const SizedBox(width: 8),
                Text(
                  'ПРОДОЛЖИТЬ ОБУЧЕНИЕ',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              lessonTitle ?? 'Выберите первый курс',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
            if (courseTitle != null) ...[
              const SizedBox(height: 4),
              Text(
                courseTitle!,
                style: TextStyle(color: scheme.onPrimaryContainer.withValues(alpha: 0.8)),
              ),
            ],
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: scheme.onPrimaryContainer.withValues(alpha: 0.15),
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Завершено $completed из $total уроков',
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 14),
            FilledButton.tonalIcon(
              onPressed: onTap,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Продолжить'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: scheme.primary),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: scheme.onSecondaryContainer),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
