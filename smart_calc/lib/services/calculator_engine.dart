import 'dart:math' as math;
import 'package:math_expressions/math_expressions.dart';

/// Core calculator engine that handles mathematical operations
class CalculatorEngine {
  String _expression = '';
  String _result = '0';
  bool _shouldResetOnNextInput = false;

  String get expression => _expression;
  String get result => _result;

  /// Appends a value to the current expression
  void append(String value) {
    if (_shouldResetOnNextInput) {
      _expression = '';
      _shouldResetOnNextInput = false;
    }

    // Prevent multiple operators in a row
    if (_isOperator(value) && _expression.isNotEmpty && _isOperator(_expression[_expression.length - 1])) {
      _expression = _expression.substring(0, _expression.length - 1);
    }

    _expression += value;
    _calculateLiveResult();
  }

  /// Appends a number to the expression
  void appendNumber(String number) {
    if (_shouldResetOnNextInput) {
      _expression = '';
      _shouldResetOnNextInput = false;
    }
    _expression += number;
    _calculateLiveResult();
  }

  /// Appends an operator to the expression
  void appendOperator(String operator) {
    // If we just calculated a result, don't reset - continue from the result
    if (_shouldResetOnNextInput) {
      _shouldResetOnNextInput = false;
    }

    if (_expression.isEmpty && operator == '-') {
      // Allow negative numbers
      _expression += operator;
      _calculateLiveResult();
      return;
    }

    if (_expression.isEmpty) return;

    // Replace last operator if the last character is an operator
    if (_isOperator(_expression[_expression.length - 1])) {
      _expression = _expression.substring(0, _expression.length - 1);
    }

    _expression += operator;
    _calculateLiveResult();
  }

  /// Deletes the last character from the expression
  void delete() {
    if (_expression.isNotEmpty) {
      _expression = _expression.substring(0, _expression.length - 1);
      if (_expression.isEmpty) {
        _result = '0';
      } else {
        _calculateLiveResult();
      }
    }
  }

  /// Clears the entire expression
  void clear() {
    _expression = '';
    _result = '0';
    _shouldResetOnNextInput = false;
  }

  /// Calculates the result of the current expression
  void calculate() {
    if (_expression.isEmpty) return;

    try {
      // Replace display operators with parseable operators
      String parseableExpression = _expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('%', '/100');

      Parser parser = Parser();
      Expression exp = parser.parse(parseableExpression);

      ContextModel contextModel = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, contextModel);

      // Format result using helper method
      _result = _formatNumber(eval);
      _expression = _result;
      _shouldResetOnNextInput = true;
    } catch (e) {
      _result = 'Error';
      _shouldResetOnNextInput = true;
    }
  }

  /// Calculates percentage with context awareness
  /// Examples: 100+25% = 125, 100*25% = 25, 100-25% = 75
  void percentage() {
    if (_expression.isEmpty) return;

    try {
      // Find the last operator and split the expression
      int lastOperatorIndex = -1;
      String? lastOperator;

      for (int i = _expression.length - 1; i >= 0; i--) {
        String char = _expression[i];
        if ((char == '+' || char == '-' || char == '×' || char == '÷' || char == '*' || char == '/') && i > 0) {
          lastOperatorIndex = i;
          lastOperator = char;
          break;
        }
      }

      if (lastOperatorIndex == -1) {
        // No operator found, just divide by 100
        String parseableExpression = _expression.replaceAll('×', '*').replaceAll('÷', '/');
        Parser parser = Parser();
        Expression exp = parser.parse(parseableExpression);
        ContextModel contextModel = ContextModel();
        double eval = exp.evaluate(EvaluationType.REAL, contextModel);
        double percentage = eval / 100;

        _result = _formatNumber(percentage);
        _expression = _result;
        _shouldResetOnNextInput = true;
        return;
      }

      // Extract base value and percentage value
      String baseExpression = _expression.substring(0, lastOperatorIndex);
      String percentageValueStr = _expression.substring(lastOperatorIndex + 1);

      // Parse base value
      String parseableBase = baseExpression.replaceAll('×', '*').replaceAll('÷', '/');
      Parser parser = Parser();
      Expression baseExp = parser.parse(parseableBase);
      ContextModel contextModel = ContextModel();
      double baseValue = baseExp.evaluate(EvaluationType.REAL, contextModel);

      // Parse percentage value
      double percentageValue = double.parse(percentageValueStr);

      double result;

      // Context-aware percentage calculation
      if (lastOperator == '+' || lastOperator == '-') {
        // For + and -, calculate percentage of base value
        double percentAmount = baseValue * (percentageValue / 100);
        if (lastOperator == '+') {
          result = baseValue + percentAmount;
        } else {
          result = baseValue - percentAmount;
        }
      } else if (lastOperator == '×' || lastOperator == '*') {
        // For ×, multiply by percentage as decimal
        result = baseValue * (percentageValue / 100);
      } else { // ÷ or /
        // For ÷, divide by percentage as decimal
        result = baseValue / (percentageValue / 100);
      }

      _result = _formatNumber(result);
      _expression = _result;
      _shouldResetOnNextInput = true;
    } catch (e) {
      _result = 'Error';
      _shouldResetOnNextInput = true;
    }
  }

  /// Helper method to format numbers consistently
  String _formatNumber(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    } else {
      return value.toStringAsFixed(8).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
  }

  /// Toggles the sign of the current number
  void toggleSign() {
    if (_expression.isEmpty || _expression == '0') return;

    try {
      double value = double.parse(_expression);
      value = -value;

      if (value == value.toInt()) {
        _expression = value.toInt().toString();
      } else {
        _expression = value.toString();
      }

      _result = _expression;
    } catch (e) {
      // If it's not a simple number, add/remove minus sign at the start
      if (_expression.startsWith('-')) {
        _expression = _expression.substring(1);
      } else {
        _expression = '-$_expression';
      }
      _result = _expression;
    }
  }

  /// Calculates square of the current value
  void square() {
    if (_expression.isEmpty) return;

    try {
      String parseableExpression = _expression.replaceAll('×', '*').replaceAll('÷', '/');

      Parser parser = Parser();
      Expression exp = parser.parse(parseableExpression);

      ContextModel contextModel = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, contextModel);

      double squared = eval * eval;

      _result = _formatNumber(squared);
      _expression = _result;
      _shouldResetOnNextInput = true;
    } catch (e) {
      _result = 'Error';
      _shouldResetOnNextInput = true;
    }
  }

  /// Calculates square root of the current value
  void squareRoot() {
    if (_expression.isEmpty) return;

    try {
      String parseableExpression = _expression.replaceAll('×', '*').replaceAll('÷', '/');

      Parser parser = Parser();
      Expression exp = parser.parse(parseableExpression);

      ContextModel contextModel = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, contextModel);

      if (eval < 0) {
        _result = 'Error';
        _shouldResetOnNextInput = true;
        return;
      }

      double sqrt = math.sqrt(eval);

      _result = _formatNumber(sqrt);
      _expression = _result;
      _shouldResetOnNextInput = true;
    } catch (e) {
      _result = 'Error';
      _shouldResetOnNextInput = true;
    }
  }

  /// Adds exponent notation (scientific notation)
  void addExponent() {
    if (_expression.isEmpty) return;

    // Check if expression already contains 'e' or 'E'
    if (_expression.contains('e') || _expression.contains('E')) return;

    _expression += 'e';
    _calculateLiveResult();
  }

  /// Adds power operator
  void addPower() {
    if (_expression.isEmpty) return;

    // Replace last operator if the last character is an operator
    if (_isOperator(_expression[_expression.length - 1])) {
      _expression = _expression.substring(0, _expression.length - 1);
    }

    _expression += '^';
    _calculateLiveResult();
  }

  /// Calculates live result without affecting the expression
  void _calculateLiveResult() {
    if (_expression.isEmpty) {
      _result = '0';
      return;
    }

    try {
      // Replace display operators with parseable operators
      String parseableExpression = _expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/');

      Parser parser = Parser();
      Expression exp = parser.parse(parseableExpression);

      ContextModel contextModel = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, contextModel);

      // Format result using helper method
      _result = _formatNumber(eval);
    } catch (e) {
      // If there's a syntax error, show clean numeric preview or 0
      // Don't show symbols in result area
      _result = '0';
    }
  }

  /// Checks if a character is an operator
  bool _isOperator(String char) {
    return char == '+' || char == '-' || char == '×' || char == '÷' || char == '*' || char == '/';
  }

  /// Resets the calculator state
  void reset() {
    _expression = '';
    _result = '0';
    _shouldResetOnNextInput = false;
  }
}
