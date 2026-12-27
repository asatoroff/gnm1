import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gnm_navigator/app/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getInt('appearance.themeMode') ?? ThemeMode.system.index;
    if (!mounted) return;
    ref.read(themeModeProvider.notifier).state = ThemeMode.values[
      index.clamp(0, ThemeMode.values.length - 1).toInt()
    ];
    setState(() => _loading = false);
  }

  Future<void> _setTheme(ThemeMode mode) async {
    ref.read(themeModeProvider.notifier).state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('appearance.themeMode', mode.index);
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Внешний вид', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (_loading)
            const LinearProgressIndicator()
          else
            DropdownButtonFormField<ThemeMode>(
              initialValue: selected,
              decoration: const InputDecoration(
                labelText: 'Тема оформления',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: ThemeMode.system, child: Text('Как в системе')),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Светлая')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Тёмная')),
              ],
              onChanged: (value) {
                if (value != null) _setTheme(value);
              },
            ),
          const SizedBox(height: 24),
          Text('О приложении', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('GNM Navigator 2.0', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('Офлайн-образовательное приложение для изучения истории и терминологии Германской новой медицины с критической оценкой медицинских утверждений.'),
                  SizedBox(height: 12),
                  Text('Все заметки, избранное и прогресс хранятся локально на устройстве. Резервную копию можно создать в разделе «Мой прогресс».'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Медицинское предупреждение\n\n'
                'ГНМ не является научно подтверждённой системой диагностики или лечения. '
                'Приложение не определяет причины симптомов, не назначает лечение и не заменяет медицинского специалиста.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
