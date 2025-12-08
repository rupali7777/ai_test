import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/unit_converter_models.dart';

class UnitConverterEngine {
  /// Convert between units in the same category
  double convertUnit({
    required double value,
    required UnitCategory category,
    required String fromUnit,
    required String toUnit,
  }) {
    final config = UnitCategoryConfig.get(category);

    // Handle temperature separately
    if (config.specialConversion && category == UnitCategory.temperature) {
      return _convertTemperature(value, fromUnit, toUnit);
    }

    // Standard conversion through base unit
    final fromDef = config.units[fromUnit];
    final toDef = config.units[toUnit];

    if (fromDef == null || toDef == null) {
      throw Exception('Invalid unit');
    }

    // Convert to base unit, then to target unit
    final baseValue = value * fromDef.toBase!;
    final result = baseValue * toDef.fromBase!;

    return result;
  }

  /// Convert temperature between Celsius, Fahrenheit, and Kelvin
  double _convertTemperature(double value, String from, String to) {
    if (from == to) return value;

    // Convert to Celsius first
    double celsius;
    switch (from) {
      case 'celsius':
        celsius = value;
        break;
      case 'fahrenheit':
        celsius = (value - 32) * 5 / 9;
        break;
      case 'kelvin':
        celsius = value - 273.15;
        break;
      default:
        throw Exception('Invalid temperature unit');
    }

    // Convert from Celsius to target
    switch (to) {
      case 'celsius':
        return celsius;
      case 'fahrenheit':
        return (celsius * 9 / 5) + 32;
      case 'kelvin':
        return celsius + 273.15;
      default:
        throw Exception('Invalid temperature unit');
    }
  }

  /// Fetch exchange rates from API
  Future<Map<String, dynamic>> fetchExchangeRates(String baseCurrency) async {
    try {
      final response = await http.get(
        Uri.parse('https://api.frankfurter.app/latest?from=$baseCurrency'),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load exchange rates');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// Convert currency
  Future<double> convertCurrency({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
  }) async {
    if (fromCurrency == toCurrency) return amount;

    final data = await fetchExchangeRates(fromCurrency);
    final rates = data['rates'] as Map<String, dynamic>;

    if (!rates.containsKey(toCurrency)) {
      throw Exception('Currency not supported');
    }

    final rate = rates[toCurrency] as num;
    return amount * rate.toDouble();
  }

  /// Calculate tip
  Map<String, double> calculateTip({
    required double billAmount,
    required double tipPercentage,
    required int numberOfPeople,
  }) {
    final tipAmount = billAmount * (tipPercentage / 100);
    final totalAmount = billAmount + tipAmount;
    final perPerson = totalAmount / numberOfPeople;

    return {
      'billAmount': billAmount,
      'tipAmount': tipAmount,
      'totalAmount': totalAmount,
      'perPerson': perPerson,
    };
  }

  /// Format number with precision
  String formatNumber(double value, {int precision = 6}) {
    // Use scientific notation for very large or very small numbers
    if (value.abs() >= 1e9 || (value.abs() < 1e-6 && value != 0)) {
      return value.toStringAsExponential(precision);
    }

    // Format with fixed precision and remove trailing zeros
    String formatted = value.toStringAsFixed(precision);
    formatted = formatted.replaceAll(RegExp(r'\.?0+$'), '');

    return formatted;
  }
}
