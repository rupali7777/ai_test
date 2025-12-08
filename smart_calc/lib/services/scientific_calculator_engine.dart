import 'dart:math' as math;
import 'package:math_expressions/math_expressions.dart';

enum AngleMode {
  degrees,
  radians,
  gradians,
}

class ScientificCalculatorEngine {
  AngleMode angleMode = AngleMode.degrees;
  double? memory;
  double? lastAnswer;

  /// Converts angle based on current mode to radians (for trig functions)
  double _toRadians(double value) {
    switch (angleMode) {
      case AngleMode.degrees:
        return value * math.pi / 180;
      case AngleMode.radians:
        return value;
      case AngleMode.gradians:
        return value * math.pi / 200;
    }
  }

  /// Converts radians to current angle mode
  double _fromRadians(double radians) {
    switch (angleMode) {
      case AngleMode.degrees:
        return radians * 180 / math.pi;
      case AngleMode.radians:
        return radians;
      case AngleMode.gradians:
        return radians * 200 / math.pi;
    }
  }

  /// Evaluates a mathematical expression with custom functions
  String evaluate(String expression) {
    try {
      // Preprocess expression to handle custom functions
      String processed = _preprocessExpression(expression);

      // Parse and evaluate
      Parser parser = Parser();
      Expression exp = parser.parse(processed);
      ContextModel contextModel = ContextModel();

      // Add constants
      contextModel.bindVariable(Variable('π'), Number(math.pi));
      contextModel.bindVariable(Variable('e'), Number(math.e));
      contextModel.bindVariable(Variable('φ'), Number(1.618033988749));

      if (lastAnswer != null) {
        contextModel.bindVariable(Variable('ANS'), Number(lastAnswer!));
        contextModel.bindVariable(Variable('Ans'), Number(lastAnswer!));
      }

      double result = exp.evaluate(EvaluationType.REAL, contextModel);

      // Handle special cases
      if (result.isNaN) return 'Error: NaN';
      if (result.isInfinite) return result.isNegative ? '-∞' : '∞';

      // Store result as last answer
      lastAnswer = result;

      // Format result
      return _formatResult(result);
    } catch (e) {
      return 'Error: ${e.toString().replaceAll('Exception: ', '')}';
    }
  }

  /// Preprocesses expression to handle scientific calculator functions
  String _preprocessExpression(String expr) {
    String result = expr;

    // Replace display symbols with parseable versions
    result = result.replaceAll('×', '*');
    result = result.replaceAll('÷', '/');
    result = result.replaceAll('−', '-');
    result = result.replaceAll('√', 'sqrt');

    // Handle special functions
    result = _handleTrigFunctions(result);
    result = _handleHyperbolicFunctions(result);
    result = _handleLogarithms(result);
    result = _handleFactorial(result);
    result = _handlePercentage(result);
    result = _handleAbsoluteValue(result);

    return result;
  }

  String _handleTrigFunctions(String expr) {
    String result = expr;

    // Regular trig functions need angle conversion
    final trigFunctions = ['sin', 'cos', 'tan'];
    for (var func in trigFunctions) {
      // Find all occurrences of the function
      RegExp regex = RegExp('$func\\(([^()]+)\\)');
      result = result.replaceAllMapped(regex, (match) {
        String arg = match.group(1)!;
        // Evaluate the argument first
        try {
          double value = double.parse(_evaluateSimple(arg));
          double radians = _toRadians(value);
          double trigResult;

          switch (func) {
            case 'sin':
              trigResult = math.sin(radians);
              break;
            case 'cos':
              trigResult = math.cos(radians);
              break;
            case 'tan':
              trigResult = math.tan(radians);
              break;
            default:
              return match.group(0)!;
          }

          return trigResult.toString();
        } catch (e) {
          return match.group(0)!;
        }
      });
    }

    // Inverse trig functions return values in current angle mode
    result = result.replaceAllMapped(RegExp(r'asin\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        double radians = math.asin(value);
        return _fromRadians(radians).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    result = result.replaceAllMapped(RegExp(r'acos\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        double radians = math.acos(value);
        return _fromRadians(radians).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    result = result.replaceAllMapped(RegExp(r'atan\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        double radians = math.atan(value);
        return _fromRadians(radians).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    // Reciprocal trig functions
    result = result.replaceAllMapped(RegExp(r'csc\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        double radians = _toRadians(value);
        return (1 / math.sin(radians)).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    result = result.replaceAllMapped(RegExp(r'sec\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        double radians = _toRadians(value);
        return (1 / math.cos(radians)).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    result = result.replaceAllMapped(RegExp(r'cot\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        double radians = _toRadians(value);
        return (1 / math.tan(radians)).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    return result;
  }

  String _handleHyperbolicFunctions(String expr) {
    String result = expr;

    // Hyperbolic functions
    result = result.replaceAllMapped(RegExp(r'sinh\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        double e = math.e;
        return ((math.pow(e, value) - math.pow(e, -value)) / 2).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    result = result.replaceAllMapped(RegExp(r'cosh\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        double e = math.e;
        return ((math.pow(e, value) + math.pow(e, -value)) / 2).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    result = result.replaceAllMapped(RegExp(r'tanh\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        double e = math.e;
        double sinh = (math.pow(e, value) - math.pow(e, -value)) / 2;
        double cosh = (math.pow(e, value) + math.pow(e, -value)) / 2;
        return (sinh / cosh).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    // Inverse hyperbolic
    result = result.replaceAllMapped(RegExp(r'asinh\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        return math.log(value + math.sqrt(value * value + 1)).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    result = result.replaceAllMapped(RegExp(r'acosh\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        return math.log(value + math.sqrt(value * value - 1)).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    result = result.replaceAllMapped(RegExp(r'atanh\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        return (0.5 * math.log((1 + value) / (1 - value))).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    return result;
  }

  String _handleLogarithms(String expr) {
    String result = expr;

    // Natural logarithm
    result = result.replaceAllMapped(RegExp(r'ln\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        return math.log(value).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    // Common logarithm (base 10)
    result = result.replaceAllMapped(RegExp(r'log\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        return (math.log(value) / math.log(10)).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    // Log base 2
    result = result.replaceAllMapped(RegExp(r'log2\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        return (math.log(value) / math.log(2)).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    return result;
  }

  String _handleFactorial(String expr) {
    String result = expr;

    result = result.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)!'), (match) {
      try {
        double value = double.parse(match.group(1)!);
        if (value < 0 || value != value.floor()) {
          return 'Error';
        }
        return _factorial(value.toInt()).toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    return result;
  }

  String _handlePercentage(String expr) {
    // Handle percentage calculations
    return expr.replaceAll('%', '/100');
  }

  String _handleAbsoluteValue(String expr) {
    String result = expr;

    result = result.replaceAllMapped(RegExp(r'abs\(([^()]+)\)'), (match) {
      try {
        double value = double.parse(_evaluateSimple(match.group(1)!));
        return value.abs().toString();
      } catch (e) {
        return match.group(0)!;
      }
    });

    return result;
  }

  String _evaluateSimple(String expr) {
    try {
      Parser parser = Parser();
      Expression exp = parser.parse(expr);
      ContextModel contextModel = ContextModel();
      double result = exp.evaluate(EvaluationType.REAL, contextModel);
      return result.toString();
    } catch (e) {
      return expr;
    }
  }

  int _factorial(int n) {
    if (n <= 1) return 1;
    if (n > 170) throw Exception('Factorial too large');
    int result = 1;
    for (int i = 2; i <= n; i++) {
      result *= i;
    }
    return result;
  }

  String _formatResult(double value) {
    // Handle very small and very large numbers with scientific notation
    if (value.abs() > 1e10 || (value.abs() < 1e-6 && value != 0)) {
      return value.toStringAsExponential(6);
    }

    // Round to avoid floating point errors
    if ((value - value.round()).abs() < 1e-10) {
      return value.round().toString();
    }

    // Show up to 10 decimal places, removing trailing zeros
    String result = value.toStringAsFixed(10);
    result = result.replaceAll(RegExp(r'\.?0+$'), '');

    return result;
  }

  /// Memory functions
  void memoryClear() {
    memory = null;
  }

  double? memoryRecall() {
    return memory;
  }

  void memoryAdd(double value) {
    memory = (memory ?? 0) + value;
  }

  void memorySubtract(double value) {
    memory = (memory ?? 0) - value;
  }

  void memoryStore(double value) {
    memory = value;
  }

  /// Toggle angle mode
  void toggleAngleMode() {
    switch (angleMode) {
      case AngleMode.degrees:
        angleMode = AngleMode.radians;
        break;
      case AngleMode.radians:
        angleMode = AngleMode.gradians;
        break;
      case AngleMode.gradians:
        angleMode = AngleMode.degrees;
        break;
    }
  }

  String getAngleModeString() {
    switch (angleMode) {
      case AngleMode.degrees:
        return 'DEG';
      case AngleMode.radians:
        return 'RAD';
      case AngleMode.gradians:
        return 'GRAD';
    }
  }
}
