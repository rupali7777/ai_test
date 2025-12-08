/// Fund type enumeration
enum FundType {
  equity,
  debt,
  gold,
  hybrid,
}

/// Fund configuration
class FundConfig {
  final FundType type;
  final String name;
  final String description;
  final String expectedReturnRange;
  final double defaultReturn;
  final String riskLevel;

  const FundConfig({
    required this.type,
    required this.name,
    required this.description,
    required this.expectedReturnRange,
    required this.defaultReturn,
    required this.riskLevel,
  });

  static const Map<FundType, FundConfig> configs = {
    FundType.equity: FundConfig(
      type: FundType.equity,
      name: 'Equity Funds',
      description: 'High-risk, high-return equity mutual funds',
      expectedReturnRange: '10-15%',
      defaultReturn: 12,
      riskLevel: 'high',
    ),
    FundType.debt: FundConfig(
      type: FundType.debt,
      name: 'Debt Funds',
      description: 'Low-risk, stable debt instruments',
      expectedReturnRange: '6-8%',
      defaultReturn: 7,
      riskLevel: 'low',
    ),
    FundType.gold: FundConfig(
      type: FundType.gold,
      name: 'Gold',
      description: 'Gold ETFs and sovereign gold bonds',
      expectedReturnRange: '7-10%',
      defaultReturn: 8,
      riskLevel: 'medium',
    ),
    FundType.hybrid: FundConfig(
      type: FundType.hybrid,
      name: 'Hybrid Funds',
      description: 'Balanced mix of equity and debt',
      expectedReturnRange: '8-11%',
      defaultReturn: 9.5,
      riskLevel: 'medium',
    ),
  };

  static FundConfig get(FundType type) => configs[type]!;
}

/// Fund allocation
class FundAllocation {
  final FundType type;
  final double allocation;
  final double expectedReturn;

  FundAllocation({
    required this.type,
    required this.allocation,
    required this.expectedReturn,
  });

  FundAllocation copyWith({
    double? allocation,
    double? expectedReturn,
  }) {
    return FundAllocation(
      type: type,
      allocation: allocation ?? this.allocation,
      expectedReturn: expectedReturn ?? this.expectedReturn,
    );
  }
}

/// Yearly data point
class YearlyData {
  final int age;
  final int year;
  final String phase;
  final double invested;
  final double corpus;
  final double withdrawal;
  final double sipAmount;

  YearlyData({
    required this.age,
    required this.year,
    required this.phase,
    required this.invested,
    required this.corpus,
    required this.withdrawal,
    required this.sipAmount,
  });
}

/// Retirement calculator inputs
class RetirementCalculatorInputs {
  final int currentAge;
  final int retirementAge;
  final double initialInvestment;
  final double totalMonthlySIP;
  final double stepUpRate;
  final List<FundAllocation> fundAllocations;
  final double monthlyExpenses;
  final double inflationRate;
  final double passiveIncome;
  final double healthInsurance;
  final double termInsurance;

  RetirementCalculatorInputs({
    required this.currentAge,
    required this.retirementAge,
    required this.initialInvestment,
    required this.totalMonthlySIP,
    required this.stepUpRate,
    required this.fundAllocations,
    required this.monthlyExpenses,
    required this.inflationRate,
    this.passiveIncome = 0,
    this.healthInsurance = 0,
    this.termInsurance = 0,
  });
}

/// Retirement calculator results
class RetirementCalculatorResults {
  final double totalCorpus;
  final int workingYears;
  final int? corpusDepletedAge;
  final double totalInvested;
  final double weightedReturn;
  final List<YearlyData> yearlyData;
  final List<String> insights;
  final List<String> suggestions;

  RetirementCalculatorResults({
    required this.totalCorpus,
    required this.workingYears,
    this.corpusDepletedAge,
    required this.totalInvested,
    required this.weightedReturn,
    required this.yearlyData,
    required this.insights,
    required this.suggestions,
  });

  String get corpusDuration {
    if (corpusDepletedAge == null) {
      return '35+ years';
    }
    final duration = corpusDepletedAge! - (workingYears + yearlyData.first.age);
    return '$duration years (until age $corpusDepletedAge)';
  }
}

/// Age-based default allocation
class AgeBasedAllocation {
  static List<FundAllocation> getDefaultAllocation(int age) {
    if (age <= 30) {
      return [
        FundAllocation(type: FundType.equity, allocation: 70, expectedReturn: 13),
        FundAllocation(type: FundType.debt, allocation: 20, expectedReturn: 7),
        FundAllocation(type: FundType.gold, allocation: 10, expectedReturn: 8),
      ];
    } else if (age <= 40) {
      return [
        FundAllocation(type: FundType.equity, allocation: 60, expectedReturn: 12),
        FundAllocation(type: FundType.debt, allocation: 30, expectedReturn: 7),
        FundAllocation(type: FundType.gold, allocation: 10, expectedReturn: 8),
      ];
    } else if (age <= 50) {
      return [
        FundAllocation(type: FundType.equity, allocation: 50, expectedReturn: 11),
        FundAllocation(type: FundType.debt, allocation: 40, expectedReturn: 7),
        FundAllocation(type: FundType.gold, allocation: 10, expectedReturn: 8),
      ];
    } else {
      return [
        FundAllocation(type: FundType.equity, allocation: 30, expectedReturn: 10),
        FundAllocation(type: FundType.debt, allocation: 60, expectedReturn: 7),
        FundAllocation(type: FundType.gold, allocation: 10, expectedReturn: 8),
      ];
    }
  }

  static List<FundAllocation> getRetirementAllocation() {
    return [
      FundAllocation(type: FundType.equity, allocation: 20, expectedReturn: 10),
      FundAllocation(type: FundType.debt, allocation: 70, expectedReturn: 7),
      FundAllocation(type: FundType.gold, allocation: 10, expectedReturn: 8),
    ];
  }
}
