import 'dart:math' as math;
import '../models/sip_calculator_inputs.dart';

class SipCalculatorEngine {
  // Tax rules
  static const double ltcgExemption = 125000;
  static const double ltcgRate = 0.125;
  static const double stcgRate = 0.20;

  /// Calculate SIP returns with step-up and inflation adjustment
  SipCalculatorResults calculate(SipCalculatorInputs inputs) {
    final int totalMonths = (inputs.timePeriod * 12).toInt();
    final double monthlyRate = inputs.annualReturn / 12 / 100;
    final double inflationMonthlyRate = inputs.inflationRate / 12 / 100;
    final double expenseRatio = inputs.expenseRatio ?? 0;

    double futureValue = inputs.lumpSum ?? 0;
    double totalInvested = inputs.lumpSum ?? 0;
    double totalDeducted = 0;
    double currentMonthlyInvestment = inputs.monthlyInvestment;

    List<YearlyBreakdown> yearlyData = [];
    int currentYear = 0;
    double yearlyInvestment = 0;
    double yearlyDeducted = 0;

    for (int month = 1; month <= totalMonths; month++) {
      // Calculate expense ratio deduction
      double deductedAmount = currentMonthlyInvestment * (expenseRatio / 100);
      double actualInvestment = currentMonthlyInvestment - deductedAmount;

      // Add to totals
      totalInvested += currentMonthlyInvestment;
      totalDeducted += deductedAmount;
      yearlyInvestment += currentMonthlyInvestment;
      yearlyDeducted += deductedAmount;

      // Compound monthly returns
      futureValue = (futureValue + actualInvestment) * (1 + monthlyRate);

      // Apply step-up yearly
      if (month % 12 == 0) {
        currentYear++;

        // Calculate inflation-adjusted value for this year
        double currentValue = futureValue / math.pow(1 + inflationMonthlyRate, month);

        // Add yearly data
        yearlyData.add(YearlyBreakdown(
          actualYear: currentYear,
          yearlyInvestment: yearlyInvestment,
          yearlyDeducted: yearlyDeducted,
          invested: totalInvested,
          futureValue: futureValue,
          currentValue: currentValue,
          monthlyInvestment: currentMonthlyInvestment,
        ));

        // Reset yearly counters
        yearlyInvestment = 0;
        yearlyDeducted = 0;

        // Increase monthly investment by step-up percentage
        currentMonthlyInvestment *= (1 + inputs.stepUpPercentage / 100);
      }
    }

    // Calculate final inflation-adjusted value
    double currentValue = futureValue / math.pow(1 + inflationMonthlyRate, totalMonths);
    double gains = futureValue - totalInvested;
    double realGains = currentValue - totalInvested;

    return SipCalculatorResults(
      totalInvested: totalInvested,
      totalDeducted: totalDeducted,
      futureValue: futureValue,
      currentValue: currentValue,
      realGains: realGains,
      gains: gains,
      yearlyData: yearlyData,
    );
  }

  /// Format currency in lakhs
  String formatCurrency(double value) {
    if (value.abs() >= 10000000) {
      // Crores
      return '₹${(value / 10000000).toStringAsFixed(2)} Cr';
    } else if (value.abs() >= 100000) {
      // Lakhs
      return '₹${(value / 100000).toStringAsFixed(2)} L';
    } else if (value.abs() >= 1000) {
      // Thousands
      return '₹${(value / 1000).toStringAsFixed(2)} K';
    } else {
      return '₹${value.toStringAsFixed(2)}';
    }
  }

  /// Format currency in full
  String formatCurrencyFull(double value) {
    return '₹${value.toStringAsFixed(2).replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        )}';
  }

  /// Calculate retirement scenario with withdrawals
  Map<String, dynamic> calculateRetirementScenario({
    required SipCalculatorResults sipResults,
    required double monthlyExpense,
    required double expenseGrowthRate,
    required double investmentAmount,
    required double safeReturnRate,
    required bool keepInvested,
    required int retirementYears,
  }) {
    double corpus = sipResults.futureValue;
    double investedPortion = corpus * (investmentAmount / 100);
    double liquidPortion = corpus - investedPortion;

    double monthlyExpenseCurrent = monthlyExpense;
    double totalWithdrawn = 0;
    double totalTaxPaid = 0;
    int monthsLasted = 0;

    final double monthlyReturnRate = safeReturnRate / 12 / 100;
    final double monthlyExpenseGrowthRate = expenseGrowthRate / 12 / 100;

    List<Map<String, dynamic>> retirementYearlyData = [];

    for (int month = 1; month <= retirementYears * 12; month++) {
      // Grow expense
      monthlyExpenseCurrent *= (1 + monthlyExpenseGrowthRate);

      // Calculate tax on withdrawal
      double taxOnWithdrawal = _calculateWithdrawalTax(
        withdrawalAmount: monthlyExpenseCurrent,
        totalCorpus: corpus,
        totalInvested: sipResults.totalInvested,
      );

      double totalNeeded = monthlyExpenseCurrent + taxOnWithdrawal;

      // Try to withdraw from liquid portion first
      if (liquidPortion >= totalNeeded) {
        liquidPortion -= totalNeeded;
        totalWithdrawn += monthlyExpenseCurrent;
        totalTaxPaid += taxOnWithdrawal;
      } else if (liquidPortion + investedPortion >= totalNeeded) {
        // Need to use invested portion
        double fromLiquid = liquidPortion;
        double fromInvested = totalNeeded - fromLiquid;
        liquidPortion = 0;
        investedPortion -= fromInvested;
        totalWithdrawn += monthlyExpenseCurrent;
        totalTaxPaid += taxOnWithdrawal;
      } else {
        // Corpus exhausted
        break;
      }

      monthsLasted = month;

      // Apply returns to invested portion
      if (keepInvested && investedPortion > 0) {
        investedPortion *= (1 + monthlyReturnRate);
      }

      // Add yearly summary
      if (month % 12 == 0) {
        retirementYearlyData.add({
          'year': month ~/ 12,
          'corpus': liquidPortion + investedPortion,
          'withdrawn': totalWithdrawn,
          'taxPaid': totalTaxPaid,
          'monthlyExpense': monthlyExpenseCurrent,
        });
      }
    }

    return {
      'monthsLasted': monthsLasted,
      'yearsLasted': monthsLasted / 12,
      'totalWithdrawn': totalWithdrawn,
      'totalTaxPaid': totalTaxPaid,
      'remainingCorpus': liquidPortion + investedPortion,
      'yearlyData': retirementYearlyData,
    };
  }

  /// Calculate tax on withdrawal (LTCG)
  double _calculateWithdrawalTax({
    required double withdrawalAmount,
    required double totalCorpus,
    required double totalInvested,
  }) {
    // Calculate gains portion of withdrawal
    double gainsPortion = (totalCorpus - totalInvested) / totalCorpus;
    double gainsInWithdrawal = withdrawalAmount * gainsPortion;

    // Apply LTCG exemption (annual limit, simplified for monthly)
    double monthlyExemption = ltcgExemption / 12;
    double taxableGains = math.max(0, gainsInWithdrawal - monthlyExemption);

    return taxableGains * ltcgRate;
  }
}
