import 'dart:math' as math;
import '../models/loan_calculator_models.dart';

class LoanCalculatorEngine {
  /// Calculate loan EMI and generate results
  LoanCalculatorResults calculate(LoanCalculatorInputs inputs) {
    // Step 1: Calculate principal
    final double principal = inputs.loanAmount - inputs.downPayment;

    // Step 2: Calculate monthly interest rate
    final double monthlyRate = inputs.interestRate / (12 * 100);

    // Step 3: Calculate EMI using standard formula
    double emi;
    if (monthlyRate == 0) {
      emi = principal / inputs.tenure;
    } else {
      emi = (principal * monthlyRate * math.pow(1 + monthlyRate, inputs.tenure)) /
          (math.pow(1 + monthlyRate, inputs.tenure) - 1);
    }

    // Step 4: Calculate with additional payment
    final double totalMonthlyPayment = emi + inputs.additionalPayment;

    // Step 5: Generate payment schedule
    final scheduleResult = _generatePaymentSchedule(
      principal: principal,
      monthlyRate: monthlyRate,
      emi: totalMonthlyPayment,
      maxTenure: inputs.tenure,
    );

    final List<PaymentScheduleEntry> paymentSchedule = scheduleResult['schedule'];
    final int actualTenure = scheduleResult['actualTenure'];
    final double totalPaid = scheduleResult['totalPaid'];
    final double totalInterest = totalPaid - principal;

    // Step 6: Calculate processing fee
    final double processingFeeAmount = (principal * inputs.processingFee) / 100;

    // Step 7: Calculate financial loss (additional costs)
    double financialLoss = processingFeeAmount;

    // Add unsecured loan charges (10% for personal/credit card)
    if (inputs.loanType == LoanType.personal || inputs.loanType == LoanType.creditCard) {
      financialLoss += principal * 0.10;
    }

    // Add auto-debit failure fees (if any)
    if (inputs.autoDebitFailureFee > 0) {
      financialLoss += inputs.autoDebitFailureFee * actualTenure;
    }

    // Step 8: Calculate total cost
    final double totalCost = totalPaid + processingFeeAmount + inputs.downPayment;

    // Step 9: Calculate interest saved (if additional payment is made)
    double interestSaved = 0;
    if (inputs.additionalPayment > 0) {
      final originalSchedule = _generatePaymentSchedule(
        principal: principal,
        monthlyRate: monthlyRate,
        emi: emi,
        maxTenure: inputs.tenure,
      );
      final double originalInterest = originalSchedule['totalPaid'] - principal;
      interestSaved = originalInterest - totalInterest;
    }

    // Step 10: Generate suggestions
    final suggestions = _generateSuggestions(inputs, emi, principal);

    return LoanCalculatorResults(
      emi: emi,
      totalInterest: totalInterest,
      totalCost: totalCost,
      principal: principal,
      processingFeeAmount: processingFeeAmount,
      financialLoss: financialLoss,
      interestSaved: interestSaved,
      actualTenure: actualTenure,
      paymentSchedule: paymentSchedule,
      suggestions: suggestions,
    );
  }

  /// Generate payment schedule
  Map<String, dynamic> _generatePaymentSchedule({
    required double principal,
    required double monthlyRate,
    required double emi,
    required int maxTenure,
  }) {
    List<PaymentScheduleEntry> schedule = [];
    double balance = principal;
    double totalPaid = 0;
    int month = 0;

    while (balance > 0.01 && month < maxTenure) {
      month++;

      // Calculate interest for this month
      final double interest = balance * monthlyRate;

      // Calculate principal component
      double principalComponent = emi - interest;

      // If this is the last payment, adjust to pay remaining balance
      if (principalComponent > balance) {
        principalComponent = balance;
      }

      // Update balance
      balance -= principalComponent;
      totalPaid += interest + principalComponent;

      // Add to schedule
      schedule.add(PaymentScheduleEntry(
        month: month,
        emi: interest + principalComponent,
        principal: principalComponent,
        interest: interest,
        balance: balance > 0 ? balance : 0,
        totalPaid: totalPaid,
      ));
    }

    return {
      'schedule': schedule,
      'actualTenure': month,
      'totalPaid': totalPaid,
    };
  }

  /// Generate smart suggestions
  List<String> _generateSuggestions(
    LoanCalculatorInputs inputs,
    double emi,
    double principal,
  ) {
    List<String> suggestions = [];
    final config = LoanTypeConfig.get(inputs.loanType);

    // Rule 1: High interest rate
    if (inputs.interestRate > config.defaultRate + 2) {
      suggestions.add(
        'Your interest rate is high. Consider shopping around for better rates.',
      );
    }

    // Rule 2: Low down payment
    if (config.requiresDownPayment &&
        inputs.downPayment < inputs.loanAmount * 0.20) {
      suggestions.add(
        'Increase down payment to reduce loan amount and EMI burden.',
      );
    }

    // Rule 3: Credit card loan warning
    if (inputs.loanType == LoanType.creditCard) {
      suggestions.add(
        'Credit card loans have very high interest. Consider personal loan as alternative.',
      );
    }

    // Rule 4: No additional payment
    if (inputs.additionalPayment == 0) {
      suggestions.add(
        'Making additional payments can significantly reduce interest burden.',
      );
    }

    // Rule 5: Large personal loan
    if (inputs.loanType == LoanType.personal && inputs.loanAmount > 1000000) {
      suggestions.add(
        'For large amounts, consider secured loans (home/car) for better rates.',
      );
    }

    // Rule 6: EMI burden
    final expectedIncome = principal / (config.minPaymentRate / 100);
    if (emi > expectedIncome * 0.5) {
      suggestions.add(
        'EMI is high relative to typical income. Consider longer tenure or higher down payment.',
      );
    }

    // Rule 7: Very short tenure
    if (inputs.tenure < 12) {
      suggestions.add(
        'Short tenure means higher EMI. Ensure cash flow can support this.',
      );
    }

    // Rule 8: Very long tenure
    if (inputs.tenure > 240) {
      suggestions.add(
        'Long tenure reduces EMI but increases total interest significantly.',
      );
    }

    return suggestions;
  }

  /// Format currency
  String formatCurrency(double value) {
    if (value.abs() >= 10000000) {
      return '₹${(value / 10000000).toStringAsFixed(2)} Cr';
    } else if (value.abs() >= 100000) {
      return '₹${(value / 100000).toStringAsFixed(2)} L';
    } else if (value.abs() >= 1000) {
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
}
