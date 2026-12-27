import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gnm_navigator/app/app.dart';

void main() {
  testWidgets('application starts on the GNM Navigator home screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: GnmNavigatorApp()));
    await tester.pumpAndSettle();
    expect(find.text('GNM Navigator'), findsOneWidget);
    expect(find.text('Обучение без догадок'), findsOneWidget);
    expect(find.text('Перейти к обучению'), findsOneWidget);
  });

  testWidgets('primary navigation opens the learning section', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: GnmNavigatorApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Обучение').last);
    await tester.pumpAndSettle();
    expect(find.text('Последовательная программа с модулями, уроками и проверкой усвоения материала.'), findsOneWidget);
  });
}
