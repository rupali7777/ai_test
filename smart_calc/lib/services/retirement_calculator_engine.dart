import 'dart:math' as math;
import '../models/retirement_calculator_models.dart';

class RetirementCalculatorEngine {
  /// Calculate retirement plan
  RetirementCalculatorResults calculate(RetirementCalculatorInputs inputs) {
    final workingYears = inputs.retirementAge - inputs.currentAge;
    final weightedReturn = _calculateWeightedReturn(inputs.fundAllocations);

    // Accumulation phase
    final accumulationData = _calculateAccumulationPhase(
      inputs: inputs,
      workingYears: workingYears,
      weightedReturn: weightedReturn,
    );

    final totalCorpus = accumulationData['corpus'];
    final totalInvested = accumulationData['invested'];
    final yearlyData = accumulationData['yearlyData'] as List<YearlyData>;

    // Withdrawal phase
    final withdrawalData = _calculateWithdrawalPhase(
      inputs: inputs,
      startingCorpus: totalCorpus,
      startAge: inputs.retirementAge,
    );

    yearlyData.addAll(withdrawalData['yearlyData'] as List<YearlyData>);
    final corpusDepletedAge = withdrawalData['depletedAge'] as int?;

    // Generate insights and suggestions
    final insights = _generateInsights(inputs, totalCorpus, corpusDepletedAge, workingYears);
    final suggestions = _generateSuggestions(inputs, totalCorpus, corpusDepletedAge, weightedReturn);

    return RetirementCalculatorResults(
      totalCorpus: totalCorpus,
      workingYears: workingYears,
      corpusDepletedAge: corpusDepletedAge,
      totalInvested: totalInvested,
      weightedReturn: weightedReturn,
      yearlyData: yearlyData,
      insights: insights,
      suggestions: suggestions,
    );
  }

  /// Calculate weighted average return
  double _calculateWeightedReturn(List<FundAllocation> allocations) {
    double weightedReturn = 0;
    for (var allocation in allocations) {
      weightedReturn += (allocation.allocation * allocation.expectedReturn) / 100;
    }
    return weightedReturn;
  }

  /// Calculate accumulation phase
  Map<String, dynamic> _calculateAccumulationPhase({
    required RetirementCalculatorInputs inputs,
    required int workingYears,
    required double weightedReturn,
  }) {
    double corpus = inputs.initialInvestment * 100000; // Convert lakhs to rupees
    double totalInvested = inputs.initialInvestment * 100000;
    List<YearlyData> yearlyData = [];

    for (int year = 1; year <= workingYears; year++) {
      // Calculate current year SIP amount with step-up
      final currentYearSIP = inputs.totalMonthlySIP * math.pow(1 + inputs.stepUpRate / 100, year - 1);

      // Annual investment
      final annualInvestment = currentYearSIP * 12;
      totalInvested += annualInvestment;

      // Apply return on existing corpus
      corpus = corpus * (1 + weightedReturn / 100);

      // Add new investments (assuming mid-year investment)
      corpus += annualInvestment;

      // Record yearly data
      yearlyData.add(YearlyData(
        age: inputs.currentAge + year,
        year: year,
        phase: 'Accumulation',
        invested: totalInvested,
        corpus: corpus,
        withdrawal: 0,
        sipAmount: currentYearSIP,
      ));
    }

    return {
      'corpus': corpus,
      'invested': totalInvested,
      'yearlyData': yearlyData,
    };
  }

  /// Calculate withdrawal phase
  Map<String, dynamic> _calculateWithdrawalPhase({
    required RetirementCalculatorInputs inputs,
    required double startingCorpus,
    required int startAge,
  }) {
    double corpus = startingCorpus;
    List<YearlyData> yearlyData = [];
    int? depletedAge;

    // Conservative allocation during retirement
    final retirementAllocations = AgeBasedAllocation.getRetirementAllocation();
    final retirementReturn = _calculateWeightedReturn(retirementAllocations);

    final workingYears = inputs.retirementAge - inputs.currentAge;

    for (int year = 1; year <= 35; year++) {
      // Calculate inflation-adjusted expenses
      final yearsFromNow = workingYears + year - 1;
      final adjustedExpenses = inputs.monthlyExpenses * math.pow(1 + inputs.inflationRate / 100, yearsFromNow);

      // Calculate annual expenses
      final monthlyNetExpenses = adjustedExpenses - inputs.passiveIncome;
      final annualExpenses = (monthlyNetExpenses * 12) + inputs.healthInsurance + inputs.termInsurance;

      // Apply return on corpus
      corpus = corpus * (1 + retirementReturn / 100);

      // Deduct expenses
      corpus -= annualExpenses;

      // Record data
      yearlyData.add(YearlyData(
        age: startAge + year,
        year: workingYears + year,
        phase: 'Retirement',
        invested: 0,
        corpus: corpus > 0 ? corpus : 0,
        withdrawal: annualExpenses,
        sipAmount: 0,
      ));

      // Check if depleted
      if (corpus <= 0 && depletedAge == null) {
        depletedAge = startAge + year;
        break;
      }
    }

    return {
      'yearlyData': yearlyData,
      'depletedAge': depletedAge,
    };
  }

  /// Generate insights
  List<String> _generateInsights(
    RetirementCalculatorInputs inputs,
    double totalCorpus,
    int? corpusDepletedAge,
    int workingYears,
  ) {
    List<String> insights = [];

    // Corpus depletion insight
    if (corpusDepletedAge != null && corpusDepletedAge < 65) {
      insights.add(
        '⚠️ Warning: Your corpus will be depleted by age $corpusDepletedAge. Consider increasing your SIP amount or reducing expenses.',
      );
    } else if (corpusDepletedAge != null && corpusDepletedAge < 75) {
      insights.add(
        '⚡ Caution: Your corpus will last until age $corpusDepletedAge. This might be sufficient, but consider having a backup plan.',
      );
    } else {
      final corpusLakhs = (totalCorpus / 100000).toStringAsFixed(2);
      insights.add(
        '✅ Congratulations! Your retirement plan looks solid. Your corpus of ₹$corpusLakhs L should last you well into your golden years.',
      );
    }

    // Step-up insight
    if (inputs.stepUpRate > 0) {
      final finalSIP = inputs.totalMonthlySIP * math.pow(1 + inputs.stepUpRate / 100, workingYears - 1);
      insights.add(
        'ℹ️ With a ${inputs.stepUpRate.toStringAsFixed(1)}% annual step-up, your monthly SIP will grow from ₹${inputs.totalMonthlySIP.toStringAsFixed(0)} to ₹${finalSIP.toStringAsFixed(0)} over $workingYears years.',
      );
    }

    // Inflation insight
    if (inputs.inflationRate > 0) {
      final inflatedExpenses = inputs.monthlyExpenses * math.pow(1 + inputs.inflationRate / 100, workingYears);
      insights.add(
        'ℹ️ With ${inputs.inflationRate.toStringAsFixed(1)}% inflation, your monthly expenses of ₹${inputs.monthlyExpenses.toStringAsFixed(0)} will grow to ₹${inflatedExpenses.toStringAsFixed(0)} by retirement.',
      );
    }

    // Passive income insight
    if (inputs.passiveIncome > inputs.monthlyExpenses * 0.5) {
      insights.add(
        '✅ Excellent! Your passive income of ₹${inputs.passiveIncome.toStringAsFixed(0)}/month covers over 50% of your retirement expenses.',
      );
    }

    return insights;
  }

  /// Generate suggestions
  List<String> _generateSuggestions(
    RetirementCalculatorInputs inputs,
    double totalCorpus,
    int? corpusDepletedAge,
    double weightedReturn,
  ) {
    List<String> suggestions = [];

    // Investment strategy
    final equityAllocation = inputs.fundAllocations
        .firstWhere((f) => f.type == FundType.equity, orElse: () => FundAllocation(type: FundType.equity, allocation: 0, expectedReturn: 0))
        .allocation;

    if (inputs.currentAge <= 35 && equityAllocation < 60) {
      suggestions.add('🎯 You\'re young! Consider increasing equity allocation to 60-70% for better long-term growth.');
    }

    if (inputs.currentAge >= 50 && equityAllocation > 50) {
      suggestions.add('🛡️ Near retirement, consider shifting to safer debt instruments (60-70% debt allocation).');
    }

    if (inputs.stepUpRate < 5) {
      suggestions.add('📈 Increase step-up rate to at least 5-7% to match salary increments and inflation.');
    }

    // Expense management
    if (inputs.monthlyExpenses > inputs.totalMonthlySIP * 5) {
      suggestions.add('💰 Your expenses are very high relative to investments. Aim to save at least 20-30% of expenses.');
    }

    if (inputs.passiveIncome == 0) {
      suggestions.add('🏠 Consider building passive income streams (rental, dividends) for retirement security.');
    }

    if (inputs.healthInsurance == 0 && inputs.currentAge > 40) {
      suggestions.add('🏥 Health insurance is crucial. Budget for adequate family health coverage.');
    }

    // Retirement planning
    final yearsToRetirement = inputs.retirementAge - inputs.currentAge;
    if (yearsToRetirement < 10) {
      suggestions.add('⏰ Less than 10 years to retirement! Maximize SIP and consider lump sum investments.');
    }

    if (corpusDepletedAge != null && corpusDepletedAge < 70) {
      suggestions.add('🚨 Corpus depletes too early. Increase SIP by 20-30% or delay retirement by 2-3 years.');
    }

    final monthlyMultiple = totalCorpus / inputs.monthlyExpenses;
    if (monthlyMultiple < 300) {
      suggestions.add('💡 Aim for corpus = 300-400x monthly expenses for 25-30 years of comfortable retirement.');
    }

    if (weightedReturn < 8) {
      suggestions.add('📊 Your weighted return of ${weightedReturn.toStringAsFixed(1)}% is conservative. Consider increasing equity allocation for better growth.');
    }

    if (inputs.totalMonthlySIP / inputs.monthlyExpenses < 0.3) {
      suggestions.add('💸 Your monthly SIP is less than 30% of your expenses. Consider increasing investments for comfortable retirement.');
    }

    return suggestions;
  }

  /// Format currency
  String formatCurrency(double value) {
    if (value >= 10000000) {
      return '₹${(value / 10000000).toStringAsFixed(2)} Cr';
    } else if (value >= 100000) {
      return '₹${(value / 100000).toStringAsFixed(2)} L';
    } else {
      return '₹${value.toStringAsFixed(0)}';
    }
  }
}
