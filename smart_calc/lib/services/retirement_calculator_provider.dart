import 'package:flutter/foundation.dart';
import '../models/retirement_calculator_models.dart';
import 'retirement_calculator_engine.dart';

class RetirementCalculatorProvider extends ChangeNotifier {
  final RetirementCalculatorEngine _engine = RetirementCalculatorEngine();

  // Input state
  int _currentAge = 30;
  int _retirementAge = 60;
  double _initialInvestment = 5; // in lakhs
  double _totalMonthlySIP = 25000;
  double _stepUpRate = 10;
  List<FundAllocation> _fundAllocations = [];
  double _monthlyExpenses = 50000;
  double _inflationRate = 6;
  double _passiveIncome = 0;
  double _healthInsurance = 0;
  double _termInsurance = 0;

  // Results
  RetirementCalculatorResults? _results;

  // Getters
  int get currentAge => _currentAge;
  int get retirementAge => _retirementAge;
  double get initialInvestment => _initialInvestment;
  double get totalMonthlySIP => _totalMonthlySIP;
  double get stepUpRate => _stepUpRate;
  List<FundAllocation> get fundAllocations => _fundAllocations;
  double get monthlyExpenses => _monthlyExpenses;
  double get inflationRate => _inflationRate;
  double get passiveIncome => _passiveIncome;
  double get healthInsurance => _healthInsurance;
  double get termInsurance => _termInsurance;
  RetirementCalculatorResults? get results => _results;

  // Setters
  void setCurrentAge(int age) {
    _currentAge = age;
    // Update fund allocations based on new age
    _fundAllocations = AgeBasedAllocation.getDefaultAllocation(age);
    _calculate();
  }

  void setRetirementAge(int age) {
    _retirementAge = age;
    _calculate();
  }

  void setInitialInvestment(double amount) {
    _initialInvestment = amount;
    _calculate();
  }

  void setTotalMonthlySIP(double amount) {
    _totalMonthlySIP = amount;
    _calculate();
  }

  void setStepUpRate(double rate) {
    _stepUpRate = rate;
    _calculate();
  }

  void setMonthlyExpenses(double amount) {
    _monthlyExpenses = amount;
    _calculate();
  }

  void setInflationRate(double rate) {
    _inflationRate = rate;
    _calculate();
  }

  void setPassiveIncome(double amount) {
    _passiveIncome = amount;
    _calculate();
  }

  void setHealthInsurance(double amount) {
    _healthInsurance = amount;
    _calculate();
  }

  void setTermInsurance(double amount) {
    _termInsurance = amount;
    _calculate();
  }

  void updateFundAllocation(FundType type, double allocation, double expectedReturn) {
    final index = _fundAllocations.indexWhere((f) => f.type == type);
    if (index != -1) {
      _fundAllocations[index] = FundAllocation(
        type: type,
        allocation: allocation,
        expectedReturn: expectedReturn,
      );
      _calculate();
    }
  }

  void resetToDefaultAllocation() {
    _fundAllocations = AgeBasedAllocation.getDefaultAllocation(_currentAge);
    _calculate();
  }

  void _calculate() {
    // Validate inputs
    if (_currentAge >= _retirementAge) {
      _results = null;
      notifyListeners();
      return;
    }

    // Ensure allocations sum to 100%
    final totalAllocation = _fundAllocations.fold(0.0, (sum, f) => sum + f.allocation);
    if ((totalAllocation - 100).abs() > 0.01) {
      // Invalid allocation
      _results = null;
      notifyListeners();
      return;
    }

    try {
      final inputs = RetirementCalculatorInputs(
        currentAge: _currentAge,
        retirementAge: _retirementAge,
        initialInvestment: _initialInvestment,
        totalMonthlySIP: _totalMonthlySIP,
        stepUpRate: _stepUpRate,
        fundAllocations: _fundAllocations,
        monthlyExpenses: _monthlyExpenses,
        inflationRate: _inflationRate,
        passiveIncome: _passiveIncome,
        healthInsurance: _healthInsurance,
        termInsurance: _termInsurance,
      );

      _results = _engine.calculate(inputs);
    } catch (e) {
      _results = null;
    }

    notifyListeners();
  }

  // Utility methods
  String formatCurrency(double value) {
    return _engine.formatCurrency(value);
  }

  // Initialize with age-based defaults
  RetirementCalculatorProvider() {
    _fundAllocations = AgeBasedAllocation.getDefaultAllocation(_currentAge);
    _calculate();
  }
}
