import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gnm_navigator/app/app.dart';
import 'package:gnm_navigator/app/providers.dart';
import 'package:gnm_navigator/data/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _testApp() => ProviderScope(
  overrides: [
    appDatabaseProvider.overrideWith((ref) async => AppDatabase.inMemory()),
  ],
  child: const GnmNavigatorApp(),
);

Future<void> _openApp(WidgetTester tester) async {
  // Exercise the phone layout, where primary navigation is a bottom bar.
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(_testApp());
  // Indeterminate progress indicators never settle, so advance frames directly.
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  SharedPreferences.setMockInitialValues({});

  tearDown(() async {
    // Restore the default test viewport between widget tests.
  });

  testWidgets('application starts on the PSY2.0 Student home screen', (tester) async {
    await _openApp(tester);
    expect(find.text('PSY2.0 Student'), findsOneWidget);
    expect(find.text('Ваше пространство\nдля обучения психологии'), findsOneWidget);
    expect(find.text('Разделы приложения'), findsOneWidget);
  });

  testWidgets('primary navigation opens the learning section', (tester) async {
    await _openApp(tester);
    // Tap the second destination by its stable position in the five-item phone bar.
    await tester.tapAt(const Offset(117, 790));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Выбирайте учебный маршрут, проходите уроки и отслеживайте освоение материала.'), findsOneWidget);
  });

  testWidgets('saved items route opens from the home section card', (tester) async {
    await _openApp(tester);
    await _tapVisible(tester, find.text('Сохранённое').last);
    expect(find.text('Пока ничего не сохранено'), findsOneWidget);
  });

  testWidgets('evidence sources screen opens from home', (tester) async {
    await _openApp(tester);
    await _tapVisible(tester, find.text('Научные источники').last);
    expect(find.text('Подборка методических ресурсов для оценки медицинских утверждений и качества исследований. Наличие источника в каталоге не означает, что он подтверждает ГНМ.'), findsOneWidget);
  });

  testWidgets('settings route opens from the home toolbar', (tester) async {
    await _openApp(tester);
    await tester.tap(find.byTooltip('Настройки'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Внешний вид'), findsOneWidget);
    expect(find.text('О приложении'), findsOneWidget);
  });
}
