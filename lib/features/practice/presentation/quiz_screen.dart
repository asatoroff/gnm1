import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gnm_navigator/app/providers.dart';
import 'package:gnm_navigator/data/content_repository.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({required this.lessonId, super.key});
  final String lessonId;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  final Map<int, int> _answers = {};
  bool _submitted = false;

  @override
  Widget build(BuildContext context) {
    final courses = ref.watch(coursesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Проверка знаний')),
      body: courses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Ошибка: $error')),
        data: (items) {
          final matches = items.expand((course) => course.lessons).where((lesson) => lesson.id == widget.lessonId);
          if (matches.isEmpty || matches.first.quiz == null) return const Center(child: Text('Тест не найден'));
          final questions = matches.first.quiz!;
          final score = questions.asMap().entries.where((entry) => _answers[entry.key] == entry.value.correctIndex).length;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(matches.first.title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              for (var i = 0; i < questions.length; i++) _questionCard(i, questions[i]),
              const SizedBox(height: 16),
              if (!_submitted)
                FilledButton(
                  onPressed: _answers.length == questions.length ? () => _finish(questions.length, score) : null,
                  child: const Text('Завершить тест'),
                )
              else ...[
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Результат: $score из ${questions.length}', style: Theme.of(context).textTheme.titleLarge),
                )),
                FilledButton(onPressed: () => context.pop(), child: const Text('Вернуться к уроку')),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _questionCard(int index, QuizQuestion question) => Card(
    margin: const EdgeInsets.only(bottom: 14),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${index + 1}. ${question.question}', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (var option = 0; option < question.options.length; option++)
          RadioListTile<int>(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: option,
            groupValue: _answers[index],
            title: Text(question.options[option]),
            onChanged: _submitted ? null : (value) => setState(() => _answers[index] = value!),
          ),
        if (_submitted)
          Text(
            '${_answers[index] == question.correctIndex ? 'Верно.' : 'Неверно.'} ${question.explanation}',
            style: TextStyle(color: _answers[index] == question.correctIndex ? Colors.green : Theme.of(context).colorScheme.error),
          ),
      ]),
    ),
  );

  Future<void> _finish(int total, int score) async {
    setState(() => _submitted = true);
    final db = await ref.read(appDatabaseProvider.future);
    await db.saveQuizAttempt(widget.lessonId, score, total);
    ref.invalidate(quizAttemptsProvider);
  }
}
