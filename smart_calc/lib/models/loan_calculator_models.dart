/// Loan type enumeration
enum LoanType {
  home,
  car,
  personal,
  creditCard,
}

/// Loan type configuration
class LoanTypeConfig {
  final LoanType type;
  final String name;
  final String interestRange;
  final double defaultRate;
  final bool requiresDownPayment;
  final double defaultDownPayment;
  final double processingFee;
  final double minPaymentRate;
  final String description;

  const LoanTypeConfig({
    required this.type,
    required this.name,
    required this.interestRange,
    required this.defaultRate,
    required this.requiresDownPayment,
    required this.defaultDownPayment,
    required this.processingFee,
    required this.minPaymentRate,
    required this.description,
  });

  static const Map<LoanType, LoanTypeConfig> configs = {
    LoanType.home: LoanTypeConfig(
      type: LoanType.home,
      name: 'Home Loan',
      interestRange: '8-12%',
      defaultRate: 8.5,
      requiresDownPayment: true,
      defaultDownPayment: 20,
      processingFee: 0.5,
      minPaymentRate: 18,
      description: 'Long-term housing finance with lower interest rates',
    ),
    LoanType.car: LoanTypeConfig(
      type: LoanType.car,
      name: 'Car Loan',
      interestRange: '7-15%',
      defaultRate: 9.5,
      requiresDownPayment: true,
      defaultDownPayment: 15,
      processingFee: 1,
      minPaymentRate: 24,
      description: 'Auto financing with moderate interest rates',
    ),
    LoanType.personal: LoanTypeConfig(
      type: LoanType.personal,
      name: 'Personal Loan',
      interestRange: '12-24%',
      defaultRate: 16,
      requiresDownPayment: false,
      defaultDownPayment: 0,
      processingFee: 2,
      minPaymentRate: 28,
      description: 'Unsecured loan with higher interest rates',
    ),
    LoanType.creditCard: LoanTypeConfig(
      type: LoanType.creditCard,
      name: 'Credit Card Loan',
      interestRange: '24-48%',
      defaultRate: 36,
      requiresDownPayment: false,
      defaultDownPayment: 0,
      processingFee: 0,
      minPaymentRate: 48,
      description: 'Revolving credit with highest interest rates',
    ),
  };

  static LoanTypeConfig get(LoanType type) => configs[type]!;
}

/// Loan calculator inputs
class LoanCalculatorInputs {
  final LoanType loanType;
  final double loanAmount;
  final double interestRate;
  final int tenure;
  final double downPayment;
  final double processingFee;
  final double additionalPayment;
  final double autoDebitFailureFee;
  final double earlyPaymentTax;

  LoanCalculatorInputs({
    required this.loanType,
    required this.loanAmount,
    required this.interestRate,
    required this.tenure,
    this.downPayment = 0,
    this.processingFee = 0,
    this.additionalPayment = 0,
    this.autoDebitFailureFee = 0,
    this.earlyPaymentTax = 0,
  });

  LoanCalculatorInputs copyWith({
    LoanType? loanType,
    double? loanAmount,
    double? interestRate,
    int? tenure,
    double? downPayment,
    double? processingFee,
    double? additionalPayment,
    double? autoDebitFailureFee,
    double? earlyPaymentTax,
  }) {
    return LoanCalculatorInputs(
      loanType: loanType ?? this.loanType,
      loanAmount: loanAmount ?? this.loanAmount,
      interestRate: interestRate ?? this.interestRate,
      tenure: tenure ?? this.tenure,
      downPayment: downPayment ?? this.downPayment,
      processingFee: processingFee ?? this.processingFee,
      additionalPayment: additionalPayment ?? this.additionalPayment,
      autoDebitFailureFee: autoDebitFailureFee ?? this.autoDebitFailureFee,
      earlyPaymentTax: earlyPaymentTax ?? this.earlyPaymentTax,
    );
  }
}

/// Payment schedule entry
class PaymentScheduleEntry {
  final int month;
  final double emi;
  final double principal;
  final double interest;
  final double balance;
  final double totalPaid;

  PaymentScheduleEntry({
    required this.month,
    required this.emi,
    required this.principal,
    required this.interest,
    required this.balance,
    required this.totalPaid,
  });
}

/// Loan calculator results
class LoanCalculatorResults {
  final double emi;
  final double totalInterest;
  final double totalCost;
  final double principal;
  final double processingFeeAmount;
  final double financialLoss;
  final double interestSaved;
  final int actualTenure;
  final List<PaymentScheduleEntry> paymentSchedule;
  final List<String> suggestions;

  LoanCalculatorResults({
    required this.emi,
    required this.totalInterest,
    required this.totalCost,
    required this.principal,
    required this.processingFeeAmount,
    required this.financialLoss,
    required this.interestSaved,
    required this.actualTenure,
    required this.paymentSchedule,
    required this.suggestions,
  });
}
