/// Enum representing different types of calculators available in the app
enum CalculatorType {
  general,
  scientific,
  interest,
  earlyRetirement,
  sip,
  unitConverter,
}

/// Extension to provide metadata for each calculator type
extension CalculatorTypeExtension on CalculatorType {
  String get title {
    switch (this) {
      case CalculatorType.general:
        return 'Plain Calculator';
      case CalculatorType.scientific:
        return 'Scientific Calculator';
      case CalculatorType.interest:
        return 'Interest Calculator';
      case CalculatorType.earlyRetirement:
        return 'Early Retirement';
      case CalculatorType.sip:
        return 'SIP Calculator';
      case CalculatorType.unitConverter:
        return 'Unit Converter';
    }
  }

  String get description {
    switch (this) {
      case CalculatorType.general:
        return 'Basic arithmetic operations';
      case CalculatorType.scientific:
        return 'Advanced mathematical operations';
      case CalculatorType.interest:
        return 'Simple & Compound Interest operations';
      case CalculatorType.earlyRetirement:
        return 'Plan your financial independence';
      case CalculatorType.sip:
        return 'Systematic Investment Plan calculator';
      case CalculatorType.unitConverter:
        return 'Convert between different units';
    }
  }

  String get icon {
    switch (this) {
      case CalculatorType.general:
        return '🔢';
      case CalculatorType.scientific:
        return '🔬';
      case CalculatorType.interest:
        return '💰';
      case CalculatorType.earlyRetirement:
        return '🏖️';
      case CalculatorType.sip:
        return '📈';
      case CalculatorType.unitConverter:
        return '📏';
    }
  }
}
