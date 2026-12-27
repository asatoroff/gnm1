import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gnm_navigator/app/providers.dart';

class PracticeScreen extends ConsumerWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => DefaultTabController(
    length: 6,
    child: Scaffold(
      appBar: AppBar(title: const Text('Практика и развитие')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.psychology_outlined, color: Theme.of(context).colorScheme.primary, size: 28),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Учебный кабинет', style: TextStyle(fontWeight: FontWeight.w700)),
                            SizedBox(height: 4),
                            Text('Кейсы, тренировка беседы, дневник, навыки, супервизия и методические памятки.'),
                            SizedBox(height: 8),
                            Text(
                              'Все упражнения учебные. Не вносите персональные данные реальных клиентов. '
                              'Приложение не выполняет диагностику и не заменяет супервизию или медицинскую помощь.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const TabBar(
              isScrollable: true,
              tabs: [
                Tab(icon: Icon(Icons.work_outline), text: 'Кейсы'),
                Tab(icon: Icon(Icons.forum_outlined), text: 'Симулятор'),
                Tab(icon: Icon(Icons.edit_note), text: 'Дневник'),
                Tab(icon: Icon(Icons.stars_outlined), text: 'Навыки'),
                Tab(icon: Icon(Icons.groups_outlined), text: 'Супервизия'),
                Tab(icon: Icon(Icons.menu_book_outlined), text: 'Памятки'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _CaseLab(ref: ref),
                  _Roleplay(ref: ref),
                  _Journal(ref: ref),
                  _Skills(ref: ref),
                  _Supervision(ref: ref),
                  const _StudyGuide(),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _save(WidgetRef ref, String kind, String title, String body) async {
  final db = await ref.read(appDatabaseProvider.future);
  await db.saveNote('workspace:' + kind + ':' + DateTime.now().microsecondsSinceEpoch.toString(), title + '\n\n' + body);
  ref.invalidate(notesProvider);
}
class _Intro extends StatelessWidget {
  const _Intro(this.title, this.text);
  final String title, text;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 6), Text(text),
  ]));
}
class _Editor extends StatelessWidget {
  const _Editor(this.label, this.controller);
  final String label; final TextEditingController controller;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 10), child: TextField(controller: controller, minLines: 2, maxLines: 5, decoration: InputDecoration(labelText: label, alignLabelWithHint: true, border: const OutlineInputBorder())));
}
class _CaseLab extends ConsumerStatefulWidget {
  const _CaseLab({required this.ref}); final WidgetRef ref;
  @override ConsumerState<_CaseLab> createState() => _CaseLabState();
}
class _CaseLabState extends ConsumerState<_CaseLab> {
  final fields = List.generate(5, (_) => TextEditingController());
  final labels = ['Вымышленная ситуация', 'Наблюдаемые факты', 'Рабочие гипотезы', 'Неизвестные данные', 'Нейтральные вопросы'];
  @override void dispose() { for (final f in fields) { f.dispose(); } super.dispose(); }
  Future<void> save() async {
    final body = List.generate(fields.length, (i) => labels[i] + ': ' + fields[i].text).join('\n\n');
    await _save(widget.ref, 'case', 'Разбор учебного случая', body);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Разбор сохранён')));
  }
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    const _Intro('Лаборатория учебных случаев', 'Отделяйте факты от интерпретаций. Формулируйте альтернативные гипотезы, не приписывайте клиенту скрытые причины. Используйте вымышленные ситуации.'),
    for (var i = 0; i < fields.length; i++) _Editor(labels[i], fields[i]),
    FilledButton.icon(onPressed: save, icon: const Icon(Icons.save), label: const Text('Сохранить разбор')),
    const _Checklist(),
  ]);
}
class _Checklist extends StatefulWidget { const _Checklist(); @override State<_Checklist> createState() => _ChecklistState(); }
class _ChecklistState extends State<_Checklist> {
  final items = ['Факты отделены от интерпретаций', 'Есть несколько гипотез', 'Учтены альтернативные объяснения', 'Отмечены неизвестные данные', 'Нет медицинских выводов'];
  final checked = <int>{};
  @override Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Проверка качества разбора', style: TextStyle(fontWeight: FontWeight.bold)),
    for (var i = 0; i < items.length; i++) CheckboxListTile(dense: true, contentPadding: EdgeInsets.zero, value: checked.contains(i), title: Text(items[i]), onChanged: (v) { setState(() { if (v == true) { checked.add(i); } else { checked.remove(i); } }); }),
    Text('Отмечено: ' + checked.length.toString() + ' из ' + items.length.toString()),
  ])));
}
class _Roleplay extends ConsumerStatefulWidget { const _Roleplay({required this.ref}); final WidgetRef ref; @override ConsumerState<_Roleplay> createState() => _RoleplayState(); }
class _RoleplayState extends ConsumerState<_Roleplay> {
  final answer = TextEditingController(); final replies = <String>[]; int step = 0; bool review = false;
  final turns = ['Я постоянно напряжён из-за новой должности и не понимаю, с чего начать разговор.', 'Наверное, я просто недостаточно сильный человек.', 'Мне кажется, вы сейчас скажете, что я сам всё усложняю.', 'Я не уверен, что готов что-то менять. Мне важно, чтобы меня услышали.'];
  @override void dispose() { answer.dispose(); super.dispose(); }
  Future<void> finish() async {
    final transcript = replies.asMap().entries.map((e) => 'Ответ ' + (e.key + 1).toString() + ': ' + e.value).join('\n\n');
    await _save(widget.ref, 'roleplay', 'Симулятор беседы', 'Сценарий: адаптация к новой работе\n\n' + transcript);
    if (mounted) setState(() { review = true; });
  }
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    const _Intro('Симулятор учебной беседы', 'Офлайн-сценарий с заранее подготовленными репликами. Это не AI-клиент и не оценка готовности к самостоятельной практике.'),
    Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Chip(label: Text('Сценарий: адаптация к новой работе')),
      Text(step < turns.length ? turns[step] : 'Сценарий завершён', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12),
      if (step < turns.length) ...[
        TextField(controller: answer, minLines: 2, maxLines: 5, onChanged: (_) { setState(() {}); }, decoration: const InputDecoration(labelText: 'Ваш ответ клиенту', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        FilledButton(onPressed: answer.text.trim().isEmpty ? null : () { setState(() { replies.add(answer.text.trim()); answer.clear(); step++; }); }, child: const Text('Ответить')),
      ] else if (!review) FilledButton(onPressed: finish, child: const Text('Сохранить и разобрать'))
      else ...[
        const Text('Самооценка беседы', style: TextStyle(fontWeight: FontWeight.bold)),
        const _Checklist(),
        OutlinedButton(onPressed: () { setState(() { step = 0; review = false; replies.clear(); }); }, child: const Text('Пройти заново')),
      ],
    ]))),
    Text('Ход беседы: ' + step.toString() + ' из ' + turns.length.toString(), textAlign: TextAlign.center),
    LinearProgressIndicator(value: step / turns.length),
  ]);
}
class _Journal extends ConsumerStatefulWidget { const _Journal({required this.ref}); final WidgetRef ref; @override ConsumerState<_Journal> createState() => _JournalState(); }
class _JournalState extends ConsumerState<_Journal> {
  final fields = List.generate(4, (_) => TextEditingController());
  final labels = ['Тема записи', 'Что я сегодня изучил', 'Мои реакции, сомнения и вопросы', 'Следующий шаг'];
  @override void dispose() { for (final f in fields) { f.dispose(); } super.dispose(); }
  Future<void> save() async {
    final body = List.generate(fields.length, (i) => labels[i] + ': ' + fields[i].text).join('\n\n');
    await _save(widget.ref, 'journal', fields[0].text.isEmpty ? 'Дневник обучения' : fields[0].text, body);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Запись сохранена')));
  }
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    const _Intro('Дневник развития', 'Рефлексируйте после занятий и упражнений. Записи хранятся локально на устройстве.'),
    for (var i = 0; i < fields.length; i++) _Editor(labels[i], fields[i]),
    FilledButton.icon(onPressed: save, icon: const Icon(Icons.save), label: const Text('Сохранить запись')),
  ]);
}
class _Skills extends ConsumerStatefulWidget { const _Skills({required this.ref}); final WidgetRef ref; @override ConsumerState<_Skills> createState() => _SkillsState(); }
class _SkillsState extends ConsumerState<_Skills> {
  final skills = ['Активное слушание', 'Открытые вопросы', 'Отражение эмоций', 'Разделение фактов и гипотез', 'Формулирование запроса', 'Профессиональные границы', 'Критическая оценка источников'];
  final values = <String, double>{}; bool loaded = false;
  @override void initState() { super.initState(); load(); }
  Future<void> load() async {
    final notes = (await ref.read(appDatabaseProvider.future)).notes();
    for (final n in notes) { final id = n['content_id'] as String; if (id.startsWith('skill:')) { values[id.substring(6)] = double.tryParse(n['body'] as String) ?? 1; } }
    if (mounted) setState(() { loaded = true; });
  }
  Future<void> save() async {
    final db = await ref.read(appDatabaseProvider.future); final notes = await db.notes();
    for (final s in skills) {
      final id = 'skill:' + s; final old = notes.where((n) => n['content_id'] == id).toList(); final v = (values[s] ?? 1).toString();
      if (old.isEmpty) { await db.saveNote(id, v); } else { await db.updateNote(old.first['id'] as int, v); }
    }
    ref.invalidate(notesProvider);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Самооценка сохранена')));
  }
  @override Widget build(BuildContext context) => !loaded ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(12), children: [
    const _Intro('Карта компетенций', 'Самооценка от 1 до 5 помогает выбрать направление практики. Это не аттестация и не подтверждение квалификации.'),
    for (final s in skills) Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(s, style: const TextStyle(fontWeight: FontWeight.w600)),
      Slider(value: values[s] ?? 1, min: 1, max: 5, divisions: 4, label: (values[s] ?? 1).round().toString(), onChanged: (v) { setState(() { values[s] = v; }); }),
      Text('Оценка: ' + (values[s] ?? 1).round().toString() + ' / 5'),
    ]))),
    FilledButton.icon(onPressed: save, icon: const Icon(Icons.save), label: const Text('Сохранить навыки')),
  ]);
}
class _Supervision extends ConsumerStatefulWidget { const _Supervision({required this.ref}); final WidgetRef ref; @override ConsumerState<_Supervision> createState() => _SupervisionState(); }
class _SupervisionState extends ConsumerState<_Supervision> {
  final fields = List.generate(4, (_) => TextEditingController());
  final labels = ['Запрос к супервизору', 'Обезличенный учебный контекст', 'Мои сомнения и затруднения', 'Обратная связь и план действий'];
  @override void dispose() { for (final f in fields) { f.dispose(); } super.dispose(); }
  Future<void> save() async {
    final body = List.generate(fields.length, (i) => labels[i] + ': ' + fields[i].text).join('\n\n');
    await _save(widget.ref, 'supervision', 'Подготовка к супервизии', body);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Подготовка сохранена')));
  }
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    const _Intro('Подготовка к супервизии', 'Сформулируйте запрос и вопросы. Не записывайте имена, контакты, адреса и другие идентифицирующие сведения клиентов.'),
    for (var i = 0; i < fields.length; i++) _Editor(labels[i], fields[i]),
    FilledButton.icon(onPressed: save, icon: const Icon(Icons.save), label: const Text('Сохранить подготовку')),
  ]);
}
class _StudyGuide extends StatefulWidget { const _StudyGuide(); @override State<_StudyGuide> createState() => _StudyGuideState(); }
class _StudyGuideState extends State<_StudyGuide> {
  final question = TextEditingController();
  String answer = 'Выберите тему или введите ключевое слово. Ответы составлены заранее и доступны полностью офлайн.';
  @override void dispose() { question.dispose(); super.dispose(); }
  void ask() {
    final q = question.text.toLowerCase();
    setState(() {
      if (q.contains('гипотез') || q.contains('причин')) { answer = 'Опишите наблюдаемые данные. Сформулируйте несколько альтернативных гипотез, укажите, что поддерживает каждую и что могло бы её опровергнуть. Временное совпадение не доказывает причинность.'; }
      else if (q.contains('вопрос')) { answer = 'Используйте нейтральные открытые формулировки: «Что для вас сейчас самое важное?», «Как вы это переживаете?», «Что вы хотели бы получить от беседы?». Не вкладывайте предполагаемый ответ в вопрос.'; }
      else if (q.contains('границ') || q.contains('компетенц')) { answer = 'Уточните запрос, оцените соответствие своей подготовки и обозначьте ограничения. При кризисе, риске для жизни или запросе вне компетенции направьте к профильной помощи.'; }
      else if (q.contains('источник') || q.contains('доказ')) { answer = 'Проверьте первоисточник, дизайн исследования, выборку, контрольную группу, заранее заданные исходы, конфликт интересов и независимое воспроизведение.'; }
      else { answer = 'Разберите вопрос по четырём пунктам: наблюдаемые факты; собственные интерпретации; альтернативные объяснения; недостающие данные. Затем сформулируйте один нейтральный открытый вопрос.'; }
    });
  }
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(12), children: [
    const _Intro('Методические памятки', 'Справочник готовых учебных подсказок. Никаких AI-запросов, аккаунтов, API-ключей или сетевых зависимостей.'),
    TextField(controller: question, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Ваш вопрос', border: OutlineInputBorder())),
    const SizedBox(height: 10),
    FilledButton.icon(onPressed: ask, icon: const Icon(Icons.lightbulb_outline), label: const Text('Найти памятку')),
    const SizedBox(height: 12),
    Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(answer))),
    const _Intro('Универсальный алгоритм разбора', 'Что я знаю? Что предполагаю? Какие есть альтернативы? Чего не хватает? Какой безопасный следующий шаг?'),
  ]);
}
