import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gnm_navigator/app/providers.dart';
import 'package:gnm_navigator/shared/presentation/section_scaffold.dart';

class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionScaffold(
    title: 'Практикум',
    description: 'Учебные упражнения по анализу информации и ведению личных заметок. Это не самодиагностика и не лечение.',
    icon: Icons.assignment_outlined,
    children: [
      _ExerciseCard(
        title: 'Разбор утверждения',
        subtitle: 'Отделите наблюдение от гипотезы и проверьте источник.',
        prompt: 'Какое утверждение вы хотите проверить? Кто его автор? Какие данные приведены? Есть ли независимое подтверждение?',
        id: 'exercise_claim_review',
      ),
      _ExerciseCard(
        title: 'Дневник обучения',
        subtitle: 'Зафиксируйте вопросы и выводы после изучения материала.',
        prompt: 'Что нового вы узнали? Что осталось непонятным? Какие источники стоит проверить дополнительно?',
        id: 'exercise_learning_journal',
      ),
      _ExerciseCard(
        title: 'Анализ учебного примера',
        subtitle: 'Разделите факты, интерпретации и неизвестные данные.',
        prompt: 'Запишите только наблюдаемые факты. Отдельно перечислите предположения и сведения, которых не хватает для вывода.',
        id: 'exercise_case_analysis',
      ),
    ],
  );
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.title, required this.subtitle, required this.prompt, required this.id});
  final String title;
  final String subtitle;
  final String prompt;
  final String id;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ExpansionTile(
      leading: const Icon(Icons.edit_note_outlined),
      title: Text(title),
      subtitle: Text(subtitle),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Align(alignment: Alignment.centerLeft, child: Text(prompt)),
        const SizedBox(height: 12),
        _ExerciseEditor(id: id),
      ],
    ),
  );
}

class _ExerciseEditor extends ConsumerStatefulWidget {
  const _ExerciseEditor({required this.id});
  final String id;
  @override
  ConsumerState<_ExerciseEditor> createState() => _ExerciseEditorState();
}

class _ExerciseEditorState extends ConsumerState<_ExerciseEditor> {
  final _controller = TextEditingController();
  bool _saved = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextField(
        controller: _controller,
        minLines: 3,
        maxLines: 8,
        decoration: const InputDecoration(
          hintText: 'Запишите свой ответ. Он сохранится только на этом устройстве.',
          border: OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() => _saved = false),
      ),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerRight,
        child: FilledButton.tonal(
          onPressed: _controller.text.trim().isEmpty ? null : () async {
            final db = await ref.read(appDatabaseProvider.future);
            await db.saveNote(widget.id, _controller.text.trim());
            ref.invalidate(notesProvider);
            setState(() => _saved = true);
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Ответ сохранён в заметках')),
            );
          },
          child: Text(_saved ? 'Сохранено' : 'Сохранить ответ'),
        ),
      ),
    ],
  );
}
