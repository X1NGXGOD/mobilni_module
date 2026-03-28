import 'package:flutter/material.dart';

import 'calculator.dart';

/// Два поля вводу, вибір операції (+ − × ÷) і кнопка обчислення.
/// [locale] — 'uk' (за замовчуванням, як у тестах) або 'en' для демо.
class CalculatorWidget extends StatefulWidget {
  const CalculatorWidget({super.key, this.locale = 'uk'});

  final String locale;

  @override
  State<CalculatorWidget> createState() => _CalculatorWidgetState();
}

class _CalculatorWidgetState extends State<CalculatorWidget> {
  final _firstController = TextEditingController();
  final _secondController = TextEditingController();
  final _calculator = Calculator();

  /// 0 — додавання, 1 — віднімання, 2 — множення, 3 — ділення.
  int _op = 0;
  String? _result;

  bool get _en => widget.locale == 'en';

  String get _submitLabel {
    if (_en) {
      return _op == 0 ? 'Add' : 'Calculate';
    }
    return _op == 0 ? 'Додати' : 'Обчислити';
  }

  @override
  void dispose() {
    _firstController.dispose();
    _secondController.dispose();
    super.dispose();
  }

  void _compute() {
    final a = double.tryParse(_firstController.text.replaceAll(',', '.'));
    final b = double.tryParse(_secondController.text.replaceAll(',', '.'));
    setState(() {
      if (a == null || b == null) {
        _result = '—';
        return;
      }
      try {
        switch (_op) {
          case 0:
            _result = _calculator.add(a, b).toString();
            break;
          case 1:
            _result = _calculator.subtract(a, b).toString();
            break;
          case 2:
            _result = _calculator.multiply(a, b).toString();
            break;
          case 3:
            _result = _calculator.divide(a, b).toString();
            break;
          default:
            _result = '—';
        }
      } on ArgumentError catch (e) {
        _result = e.message ??
            (_en ? 'Division by zero' : 'Ділення на нуль');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final resultPrefix = _en ? 'Result: ' : 'Результат: ';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('calc_first'),
          controller: _firstController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: _en ? 'First number' : 'Перше число',
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('calc_second'),
          controller: _secondController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: _en ? 'Second number' : 'Друге число',
          ),
        ),
        const SizedBox(height: 12),
        Text(_en ? 'Operation' : 'Операція', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('+')),
            ButtonSegment(value: 1, label: Text('−')),
            ButtonSegment(value: 2, label: Text('×')),
            ButtonSegment(value: 3, label: Text('÷')),
          ],
          selected: {_op},
          onSelectionChanged: (Set<int> selection) {
            if (selection.isEmpty) return;
            setState(() => _op = selection.first);
          },
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          key: const Key('calc_compute'),
          onPressed: _compute,
          child: Text(_submitLabel),
        ),
        if (_result != null) ...[
          const SizedBox(height: 12),
          Text(
            '$resultPrefix$_result',
            key: const Key('calc_result'),
          ),
        ],
      ],
    );
  }
}
