import 'package:flutter/foundation.dart';
import 'scientific_calculator_engine.dart';
import 'calculation_history_service.dart';
import '../models/calculation_history.dart';

class ScientificCalculatorProvider extends ChangeNotifier {
  final ScientificCalculatorEngine _engine = ScientificCalculatorEngine();
  final CalculationHistoryService _historyService = CalculationHistoryService();

  String _expression = '';
  String _result = '0';
  bool _isSecondFunction = false;
  bool _isHyperbolic = false;

  String get expression => _expression;
  String get result => _result;
  bool get isSecondFunction => _isSecondFunction;
  bool get isHyperbolic => _isHyperbolic;
  String get angleMode => _engine.getAngleModeString();
  double? get memory => _engine.memory;

  /// Handle button press
  void onButtonPressed(String value) {
    switch (value) {
      case 'C':
        _clear();
        break;
      case 'AC':
        _allClear();
        break;
      case '⌫':
      case 'DEL':
        _delete();
        break;
      case '=':
        _calculate();
        break;
      case '2nd':
      case 'SHIFT':
        _toggleSecondFunction();
        break;
      case 'HYP':
        _toggleHyperbolic();
        break;
      case 'MODE':
        _toggleAngleMode();
        break;
      case 'ANS':
      case 'Ans':
        _insertAns();
        break;
      case 'MC':
        _memoryClear();
        break;
      case 'MR':
        _memoryRecall();
        break;
      case 'M+':
        _memoryAdd();
        break;
      case 'M-':
        _memorySubtract();
        break;
      case 'MS':
        _memoryStore();
        break;
      case 'π':
        _appendToExpression('π');
        break;
      case 'e':
        _appendToExpression('e');
        break;
      case 'x²':
        _appendSquare();
        break;
      case 'x³':
        _appendCube();
        break;
      case '√':
        _appendFunction('sqrt');
        break;
      case '³√':
        _appendCubeRoot();
        break;
      case 'xʸ':
      case '^':
        _appendToExpression('^');
        break;
      case '10ˣ':
        _appendPowerOf10();
        break;
      case 'eˣ':
        _appendPowerOfE();
        break;
      case '2ˣ':
        _appendPowerOf2();
        break;
      case 'log':
        _appendFunction('log');
        break;
      case 'ln':
        _appendFunction('ln');
        break;
      case 'log₂':
      case 'log2':
        _appendFunction('log2');
        break;
      case 'sin':
        _appendFunction(_isHyperbolic ? 'sinh' : (_isSecondFunction ? 'asin' : 'sin'));
        _resetModifiers();
        break;
      case 'cos':
        _appendFunction(_isHyperbolic ? 'cosh' : (_isSecondFunction ? 'acos' : 'cos'));
        _resetModifiers();
        break;
      case 'tan':
        _appendFunction(_isHyperbolic ? 'tanh' : (_isSecondFunction ? 'atan' : 'tan'));
        _resetModifiers();
        break;
      case 'csc':
        _appendFunction('csc');
        break;
      case 'sec':
        _appendFunction('sec');
        break;
      case 'cot':
        _appendFunction('cot');
        break;
      case '1/x':
      case 'x⁻¹':
        _appendReciprocal();
        break;
      case '!':
        _appendToExpression('!');
        break;
      case 'abs':
      case '|x|':
        _appendFunction('abs');
        break;
      case '±':
        _toggleSign();
        break;
      case '%':
        _appendToExpression('%');
        break;
      case 'EXP':
      case 'E':
        _appendScientificNotation();
        break;
      case '(':
      case ')':
      case '+':
      case '−':
      case '×':
      case '÷':
      case '.':
      case '0':
      case '1':
      case '2':
      case '3':
      case '4':
      case '5':
      case '6':
      case '7':
      case '8':
      case '9':
        _appendToExpression(value);
        break;
      default:
        _appendToExpression(value);
        break;
    }
  }

  void _appendToExpression(String value) {
    if (_expression == '0' || _result == _expression) {
      _expression = value;
    } else {
      _expression += value;
    }
    _liveCalculate();
    notifyListeners();
  }

  void _appendFunction(String function) {
    if (_expression == '0' || _result == _expression) {
      _expression = '$function(';
    } else {
      _expression += '$function(';
    }
    _liveCalculate();
    notifyListeners();
  }

  void _appendSquare() {
    if (_expression.isEmpty || _expression == '0') return;
    _expression = '($_expression)^2';
    _liveCalculate();
    notifyListeners();
  }

  void _appendCube() {
    if (_expression.isEmpty || _expression == '0') return;
    _expression = '($_expression)^3';
    _liveCalculate();
    notifyListeners();
  }

  void _appendCubeRoot() {
    _expression += '(^(1/3)';
    _liveCalculate();
    notifyListeners();
  }

  void _appendPowerOf10() {
    _expression += '10^(';
    _liveCalculate();
    notifyListeners();
  }

  void _appendPowerOfE() {
    _expression += 'e^(';
    _liveCalculate();
    notifyListeners();
  }

  void _appendPowerOf2() {
    _expression += '2^(';
    _liveCalculate();
    notifyListeners();
  }

  void _appendReciprocal() {
    if (_expression.isEmpty || _expression == '0') return;
    _expression = '1/($_expression)';
    _liveCalculate();
    notifyListeners();
  }

  void _appendScientificNotation() {
    _appendToExpression('E');
  }

  void _toggleSign() {
    if (_expression.isEmpty || _expression == '0') return;

    // If the expression starts with -, remove it; otherwise, add it
    if (_expression.startsWith('-')) {
      _expression = _expression.substring(1);
    } else {
      _expression = '-$_expression';
    }
    _liveCalculate();
    notifyListeners();
  }

  void _clear() {
    _expression = '';
    _result = '0';
    notifyListeners();
  }

  void _allClear() {
    _expression = '';
    _result = '0';
    _engine.memoryClear();
    _isSecondFunction = false;
    _isHyperbolic = false;
    notifyListeners();
  }

  void _delete() {
    if (_expression.isNotEmpty) {
      _expression = _expression.substring(0, _expression.length - 1);
      _liveCalculate();
      notifyListeners();
    }
  }

  void _calculate() {
    if (_expression.isEmpty) return;

    String calculatedResult = _engine.evaluate(_expression);
    _result = calculatedResult;

    // Save to history if successful calculation
    if (!calculatedResult.startsWith('Error')) {
      _saveToHistory(_expression, calculatedResult);
    }

    notifyListeners();
  }

  void _liveCalculate() {
    if (_expression.isEmpty) {
      _result = '0';
      return;
    }

    // Try to calculate in real-time for preview
    try {
      String calculatedResult = _engine.evaluate(_expression);
      if (!calculatedResult.startsWith('Error')) {
        _result = calculatedResult;
      }
    } catch (e) {
      // Don't update result if there's an error during live calculation
    }
  }

  void _toggleSecondFunction() {
    _isSecondFunction = !_isSecondFunction;
    notifyListeners();
  }

  void _toggleHyperbolic() {
    _isHyperbolic = !_isHyperbolic;
    notifyListeners();
  }

  void _toggleAngleMode() {
    _engine.toggleAngleMode();
    notifyListeners();
  }

  void _insertAns() {
    if (_engine.lastAnswer != null) {
      _appendToExpression(_engine.lastAnswer.toString());
    }
  }

  void _memoryClear() {
    _engine.memoryClear();
    notifyListeners();
  }

  void _memoryRecall() {
    double? memValue = _engine.memoryRecall();
    if (memValue != null) {
      _appendToExpression(memValue.toString());
    }
  }

  void _memoryAdd() {
    if (_result != '0' && !_result.startsWith('Error')) {
      double value = double.tryParse(_result) ?? 0;
      _engine.memoryAdd(value);
      notifyListeners();
    }
  }

  void _memorySubtract() {
    if (_result != '0' && !_result.startsWith('Error')) {
      double value = double.tryParse(_result) ?? 0;
      _engine.memorySubtract(value);
      notifyListeners();
    }
  }

  void _memoryStore() {
    if (_result != '0' && !_result.startsWith('Error')) {
      double value = double.tryParse(_result) ?? 0;
      _engine.memoryStore(value);
      notifyListeners();
    }
  }

  void _resetModifiers() {
    _isSecondFunction = false;
    _isHyperbolic = false;
  }

  Future<void> _saveToHistory(String expression, String result) async {
    await _historyService.addCalculation(
      expression: expression,
      result: result,
    );
  }

  List<CalculationHistory> get history {
    return _historyService.history;
  }

  Future<void> clearHistory() async {
    await _historyService.clearHistory();
    notifyListeners();
  }

  Future<void> deleteHistoryItem(String id) async {
    await _historyService.removeCalculation(id);
    notifyListeners();
  }

  Future<void> updateHistoryName(String id, String name) async {
    await _historyService.updateCalculationName(id, name);
    notifyListeners();
  }

  void loadFromHistory(CalculationHistory history) {
    _expression = history.expression;
    _result = history.result;
    notifyListeners();
  }

  void setExpression(String expression) {
    _expression = expression;
    _liveCalculate();
    notifyListeners();
  }
}
