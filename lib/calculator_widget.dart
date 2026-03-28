import 'package:flutter/material.dart';

import 'calculator.dart';

/// Два поля вводу та кнопка «Додати» — для widget-тестів (завдання 4).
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

  String? _result;

  bool get _en => widget.locale == 'en';

  @override
  void dispose() {
    _firstController.dispose();
    _secondController.dispose();
    super.dispose();
  }

  void _onAdd() {
    final a = double.tryParse(_firstController.text.replaceAll(',', '.'));
    final b = double.tryParse(_secondController.text.replaceAll(',', '.'));
    setState(() {
      if (a == null || b == null) {
        _result = '—';
        return;
      }
      _result = _calculator.add(a, b).toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    final addLabel = _en ? 'Add' : 'Додати';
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
        ElevatedButton(
          onPressed: _onAdd,
          child: Text(addLabel),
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
