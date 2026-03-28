import 'package:flutter_test/flutter_test.dart';
import 'package:modular_control/calculator.dart';

void main() {
  group('Calculator', () {
    late Calculator calculator;

    setUp(() {
      calculator = Calculator();
    });

    test('додавання двох додатних чисел', () {
      expect(calculator.add(2, 3), 5.0);
    });

    test('додавання від\'ємних чисел', () {
      expect(calculator.add(-4, -1), -5.0);
    });

    test('віднімання', () {
      expect(calculator.subtract(10, 4), 6.0);
    });

    test('множення', () {
      expect(calculator.multiply(3, 7), 21.0);
    });

    test('ділення', () {
      expect(calculator.divide(8, 2), 4.0);
    });

    test('ділення на нуль кидає ArgumentError', () {
      expect(
        () => calculator.divide(5, 0),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
