import 'package:flutter/foundation.dart';
import '../models/sip_calculator_inputs.dart';
import 'sip_calculator_engine.dart';

class SipCalculatorProvider extends ChangeNotifier {
  final SipCalculatorEngine _engine = SipCalculatorEngine();

  // Basic inputs
  double _monthlyInvestment = 10000;
  double _annualReturn = 12;
  double _timePeriod = 10;
  double _stepUpPercentage = 10;
  double _inflationRate = 6;
  double? _lumpSum;
  double? _expenseRatio;

  // Expense scenario inputs
  double? _monthlyExpense;
  double? _expenseGrowthRate;
  double? _investmentAmount;
  double? _safeReturnRate;
  bool _keepInvested = true;
  bool _showExpenseScenario = false;

  // Results
  SipCalculatorResults? _results;
  Map<String, dynamic>? _retirementResults;

  // Getters for inputs
  double get monthlyInvestment => _monthlyInvestment;
  double get annualReturn => _annualReturn;
  double get timePeriod => _timePeriod;
  double get stepUpPercentage => _stepUpPercentage;
  double get inflationRate => _inflationRate;
  double? get lumpSum => _lumpSum;
  double? get expenseRatio => _expenseRatio;
  double? get monthlyExpense => _monthlyExpense;
  double? get expenseGrowthRate => _expenseGrowthRate;
  double? get investmentAmount => _investmentAmount;
  double? get safeReturnRate => _safeReturnRate;
  bool get keepInvested => _keepInvested;
  bool get showExpenseScenario => _showExpenseScenario;

  // Getters for results
  SipCalculatorResults? get results => _results;
  Map<String, dynamic>? get retirementResults => _retirementResults;

  // Setters
  void setMonthlyInvestment(double value) {
    _monthlyInvestment = value;
    calculate();
  }

  void setAnnualReturn(double value) {
    _annualReturn = value;
    calculate();
  }

  void setTimePeriod(double value) {
    _timePeriod = value;
    calculate();
  }

  void setStepUpPercentage(double value) {
    _stepUpPercentage = value;
    calculate();
  }

  void setInflationRate(double value) {
    _inflationRate = value;
    calculate();
  }

  void setLumpSum(double? value) {
    _lumpSum = value;
    calculate();
  }

  void setExpenseRatio(double? value) {
    _expenseRatio = value;
    calculate();
  }

  void setMonthlyExpense(double? value) {
    _monthlyExpense = value;
    if (_showExpenseScenario) {
      calculateRetirementScenario();
    }
  }

  void setExpenseGrowthRate(double? value) {
    _expenseGrowthRate = value;
    if (_showExpenseScenario) {
      calculateRetirementScenario();
    }
  }

  void setInvestmentAmount(double? value) {
    _investmentAmount = value;
    if (_showExpenseScenario) {
      calculateRetirementScenario();
    }
  }

  void setSafeReturnRate(double? value) {
    _safeReturnRate = value;
    if (_showExpenseScenario) {
      calculateRetirementScenario();
    }
  }

  void setKeepInvested(bool value) {
    _keepInvested = value;
    if (_showExpenseScenario) {
      calculateRetirementScenario();
    }
  }

  void toggleExpenseScenario() {
    _showExpenseScenario = !_showExpenseScenario;
    if (_showExpenseScenario) {
      // Set default values if not set
      _monthlyExpense ??= 50000;
      _expenseGrowthRate ??= 6;
      _investmentAmount ??= 70;
      _safeReturnRate ??= 8;
      calculateRetirementScenario();
    } else {
      _retirementResults = null;
    }
    notifyListeners();
  }

  /// Calculate SIP returns
  void calculate() {
    final inputs = SipCalculatorInputs(
      monthlyInvestment: _monthlyInvestment,
      annualReturn: _annualReturn,
      timePeriod: _timePeriod,
      stepUpPercentage: _stepUpPercentage,
      inflationRate: _inflationRate,
      lumpSum: _lumpSum,
      expenseRatio: _expenseRatio,
      monthlyExpense: _monthlyExpense,
      expenseGrowthRate: _expenseGrowthRate,
      investmentAmount: _investmentAmount,
      safeReturnRate: _safeReturnRate,
      keepInvested: _keepInvested,
    );

    _results = _engine.calculate(inputs);

    // Recalculate retirement scenario if active
    if (_showExpenseScenario) {
      calculateRetirementScenario();
    }

    notifyListeners();
  }

  /// Calculate retirement scenario
  void calculateRetirementScenario() {
    if (_results == null) return;
    if (_monthlyExpense == null || _expenseGrowthRate == null ||
        _investmentAmount == null || _safeReturnRate == null) {
      return;
    }

    _retirementResults = _engine.calculateRetirementScenario(
      sipResults: _results!,
      monthlyExpense: _monthlyExpense!,
      expenseGrowthRate: _expenseGrowthRate!,
      investmentAmount: _investmentAmount!,
      safeReturnRate: _safeReturnRate!,
      keepInvested: _keepInvested,
      retirementYears: 30, // Default 30 years retirement period
    );

    notifyListeners();
  }

  /// Reset to default values
  void reset() {
    _monthlyInvestment = 10000;
    _annualReturn = 12;
    _timePeriod = 10;
    _stepUpPercentage = 10;
    _inflationRate = 6;
    _lumpSum = null;
    _expenseRatio = null;
    _monthlyExpense = null;
    _expenseGrowthRate = null;
    _investmentAmount = null;
    _safeReturnRate = null;
    _keepInvested = true;
    _showExpenseScenario = false;
    _results = null;
    _retirementResults = null;
    calculate();
  }
}
