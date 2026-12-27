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
  await tester.pumpWidget(_testApp());
  // The app intentionally contains indeterminate loading indicators while async providers resolve.
  // pumpAndSettle would wait forever for those animations, so advance the frame clock directly.
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  SharedPreferences.setMockInitialValues({});

  testWidgets('application starts on the PSY2.0 Student home screen', (tester) async {
    await _openApp(tester);
    expect(find.text('PSY2.0 Student'), findsOneWidget);
    expect(find.text('Учебная среда будущего психолога'), findsOneWidget);
    expect(find.text('Открыть программу'), findsOneWidget);
  });

  testWidgets('primary navigation opens the learning section', (tester) async {
    await _openApp(tester);
    await tester.tap(find.text('Обучение').last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('Последовательная программа: курсы, уроки и проверка усвоения материала.'),
      findsOneWidget,
    );
  });

  testWidgets('saved items route opens from the home toolbar', (tester) async {
    await _openApp(tester);
    await tester.tap(find.byTooltip('Сохранённое'));
    // The saved screen contains asynchronous database providers and an
    // indeterminate loading indicator, so pump the route transition directly.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Сохранённое'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Пока ничего не сохранено'), findsOneWidget);
  });

  testWidgets('evidence sources screen opens from home', (tester) async {
    await _openApp(tester);
    final sourcesLink = find.text('Научные источники');
    // ListView lazily builds off-screen children; scroll until this tile exists.
    await tester.scrollUntilVisible(sourcesLink, 300);
    await tester.tap(sourcesLink);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Научные источники'), findsOneWidget);
    expect(
      find.text('Cochrane Handbook for Systematic Reviews of Interventions'),
      findsOneWidget,
    );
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
