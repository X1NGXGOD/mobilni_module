import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:modular_control/calculator_widget.dart';

void main() {
  group('CalculatorWidget', () {
    Widget wrap(Widget child) {
      return MaterialApp(
        home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: child)),
      );
    }

    testWidgets('є два TextField і кнопка «Додати»', (tester) async {
      await tester.pumpWidget(wrap(const CalculatorWidget()));

      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('Додати'), findsOneWidget);
    });

    testWidgets('після введення чисел і натискання показується результат', (tester) async {
      await tester.pumpWidget(wrap(const CalculatorWidget()));

      await tester.enterText(find.byKey(const Key('calc_first')), '2');
      await tester.enterText(find.byKey(const Key('calc_second')), '3');
      await tester.tap(find.text('Додати'));
      await tester.pump();

      final result = tester.widget<Text>(find.byKey(const Key('calc_result')));
      expect(result.data, 'Результат: 5.0');
    });
  });
}
