import 'package:flutter/foundation.dart';
import 'calculator_engine.dart';
import 'calculation_history_service.dart';

/// Provider class for managing calculator state using the Provider pattern
class CalculatorProvider with ChangeNotifier {
  final CalculatorEngine _engine = CalculatorEngine();
  final CalculationHistoryService _historyService = CalculationHistoryService();

  String get expression => _engine.expression;
  String get result => _engine.result;

  /// Handles button press events
  void onButtonPressed(String value) {
    switch (value) {
      case 'C':
        _engine.clear();
        break;
      case '⌫':
        _engine.delete();
        break;
      case '=':
        final currentExpression = _engine.expression;
        _engine.calculate();
        // Save to history after calculation
        if (_engine.result != 'Error' && _engine.result != currentExpression) {
          _historyService.addCalculation(
            expression: currentExpression,
            result: _engine.result,
          );
        }
        break;
      case '%':
        _engine.percentage();
        break;
      case '()':
        _handleParentheses();
        break;
      case '+/-':
        _engine.toggleSign();
        break;
      case 'x²':
        _engine.square();
        break;
      case '√':
        _engine.squareRoot();
        break;
      case 'EXP':
        _engine.addExponent();
        break;
      case 'x^y':
        _engine.addPower();
        break;
      case '+':
      case '-':
      case '×':
      case '÷':
        _engine.appendOperator(value);
        break;
      default:
        _engine.appendNumber(value);
        break;
    }
    notifyListeners();
  }

  /// Handles parentheses input
  void _handleParentheses() {
    int openCount = '('.allMatches(_engine.expression).length;
    int closeCount = ')'.allMatches(_engine.expression).length;

    if (openCount > closeCount) {
      _engine.append(')');
    } else {
      _engine.append('(');
    }
  }

  /// Resets the calculator
  void reset() {
    _engine.reset();
    notifyListeners();
  }

  /// Loads an expression from history
  void loadExpression(String expression) {
    _engine.reset();
    for (int i = 0; i < expression.length; i++) {
      final char = expression[i];
      if (_isOperator(char)) {
        _engine.appendOperator(char);
      } else {
        _engine.appendNumber(char);
      }
    }
    notifyListeners();
  }

  bool _isOperator(String char) {
    return char == '+' || char == '-' || char == '×' || char == '÷' || char == '*' || char == '/';
  }
}
