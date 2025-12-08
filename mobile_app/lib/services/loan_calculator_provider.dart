import 'package:flutter/foundation.dart';
import '../models/loan_calculator_models.dart';
import 'loan_calculator_engine.dart';

class LoanCalculatorProvider extends ChangeNotifier {
  final LoanCalculatorEngine _engine = LoanCalculatorEngine();

  // Inputs
  LoanType _loanType = LoanType.home;
  double _loanAmount = 2500000;
  double _interestRate = 8.5;
  int _tenure = 240;
  double _downPayment = 500000;
  double _processingFee = 0.5;
  double _additionalPayment = 0;
  double _autoDebitFailureFee = 0;
  double _earlyPaymentTax = 3;

  // Results
  LoanCalculatorResults? _results;

  // Getters
  LoanType get loanType => _loanType;
  double get loanAmount => _loanAmount;
  double get interestRate => _interestRate;
  int get tenure => _tenure;
  double get downPayment => _downPayment;
  double get processingFee => _processingFee;
  double get additionalPayment => _additionalPayment;
  double get autoDebitFailureFee => _autoDebitFailureFee;
  double get earlyPaymentTax => _earlyPaymentTax;
  LoanCalculatorResults? get results => _results;

  LoanTypeConfig get currentLoanConfig => LoanTypeConfig.get(_loanType);

  // Setters
  void setLoanType(LoanType type) {
    _loanType = type;
    final config = LoanTypeConfig.get(type);

    // Update interest rate to default for this loan type
    _interestRate = config.defaultRate;

    // Update processing fee to default for this loan type
    _processingFee = config.processingFee;

    // Update down payment based on requirement
    if (config.requiresDownPayment) {
      _downPayment = _loanAmount * (config.defaultDownPayment / 100);
    } else {
      _downPayment = 0;
    }

    calculate();
  }

  void setLoanAmount(double value) {
    _loanAmount = value;

    // Update down payment if loan type requires it
    final config = LoanTypeConfig.get(_loanType);
    if (config.requiresDownPayment) {
      _downPayment = _loanAmount * (config.defaultDownPayment / 100);
    }

    calculate();
  }

  void setInterestRate(double value) {
    _interestRate = value;
    calculate();
  }

  void setTenure(int value) {
    _tenure = value;
    calculate();
  }

  void setDownPayment(double value) {
    _downPayment = value;
    calculate();
  }

  void setProcessingFee(double value) {
    _processingFee = value;
    calculate();
  }

  void setAdditionalPayment(double value) {
    _additionalPayment = value;
    calculate();
  }

  void setAutoDebitFailureFee(double value) {
    _autoDebitFailureFee = value;
    calculate();
  }

  void setEarlyPaymentTax(double value) {
    _earlyPaymentTax = value;
    calculate();
  }

  /// Calculate loan
  void calculate() {
    final inputs = LoanCalculatorInputs(
      loanType: _loanType,
      loanAmount: _loanAmount,
      interestRate: _interestRate,
      tenure: _tenure,
      downPayment: _downPayment,
      processingFee: _processingFee,
      additionalPayment: _additionalPayment,
      autoDebitFailureFee: _autoDebitFailureFee,
      earlyPaymentTax: _earlyPaymentTax,
    );

    _results = _engine.calculate(inputs);
    notifyListeners();
  }

  /// Reset to defaults for current loan type
  void reset() {
    final config = LoanTypeConfig.get(_loanType);

    _loanAmount = _loanType == LoanType.home ? 2500000 : (_loanType == LoanType.car ? 800000 : 200000);
    _interestRate = config.defaultRate;
    _tenure = _loanType == LoanType.home ? 240 : (_loanType == LoanType.car ? 60 : 36);
    _downPayment = config.requiresDownPayment ? _loanAmount * (config.defaultDownPayment / 100) : 0;
    _processingFee = config.processingFee;
    _additionalPayment = 0;
    _autoDebitFailureFee = 0;
    _earlyPaymentTax = 3;

    calculate();
  }
}
