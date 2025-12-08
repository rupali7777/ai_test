/// Model for SIP Calculator Inputs
class SipCalculatorInputs {
  // Basic inputs
  final double monthlyInvestment;
  final double annualReturn;
  final double timePeriod;
  final double stepUpPercentage;
  final double inflationRate;
  final double? lumpSum;
  final double? expenseRatio;

  // Expense scenario inputs
  final double? monthlyExpense;
  final double? expenseGrowthRate;
  final double? investmentAmount;
  final double? safeReturnRate;
  final bool keepInvested;

  SipCalculatorInputs({
    required this.monthlyInvestment,
    required this.annualReturn,
    required this.timePeriod,
    required this.stepUpPercentage,
    required this.inflationRate,
    this.lumpSum,
    this.expenseRatio,
    this.monthlyExpense,
    this.expenseGrowthRate,
    this.investmentAmount,
    this.safeReturnRate,
    this.keepInvested = true,
  });

  SipCalculatorInputs copyWith({
    double? monthlyInvestment,
    double? annualReturn,
    double? timePeriod,
    double? stepUpPercentage,
    double? inflationRate,
    double? lumpSum,
    double? expenseRatio,
    double? monthlyExpense,
    double? expenseGrowthRate,
    double? investmentAmount,
    double? safeReturnRate,
    bool? keepInvested,
  }) {
    return SipCalculatorInputs(
      monthlyInvestment: monthlyInvestment ?? this.monthlyInvestment,
      annualReturn: annualReturn ?? this.annualReturn,
      timePeriod: timePeriod ?? this.timePeriod,
      stepUpPercentage: stepUpPercentage ?? this.stepUpPercentage,
      inflationRate: inflationRate ?? this.inflationRate,
      lumpSum: lumpSum ?? this.lumpSum,
      expenseRatio: expenseRatio ?? this.expenseRatio,
      monthlyExpense: monthlyExpense ?? this.monthlyExpense,
      expenseGrowthRate: expenseGrowthRate ?? this.expenseGrowthRate,
      investmentAmount: investmentAmount ?? this.investmentAmount,
      safeReturnRate: safeReturnRate ?? this.safeReturnRate,
      keepInvested: keepInvested ?? this.keepInvested,
    );
  }
}

/// Yearly breakdown data for SIP investment
class YearlyBreakdown {
  final int actualYear;
  final double yearlyInvestment;
  final double yearlyDeducted;
  final double invested;
  final double futureValue;
  final double currentValue;
  final double monthlyInvestment;

  YearlyBreakdown({
    required this.actualYear,
    required this.yearlyInvestment,
    required this.yearlyDeducted,
    required this.invested,
    required this.futureValue,
    required this.currentValue,
    required this.monthlyInvestment,
  });
}

/// SIP Calculator Results
class SipCalculatorResults {
  final double totalInvested;
  final double totalDeducted;
  final double futureValue;
  final double currentValue;
  final double realGains;
  final double gains;
  final List<YearlyBreakdown> yearlyData;

  SipCalculatorResults({
    required this.totalInvested,
    required this.totalDeducted,
    required this.futureValue,
    required this.currentValue,
    required this.realGains,
    required this.gains,
    required this.yearlyData,
  });
}
