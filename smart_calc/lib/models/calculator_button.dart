import 'package:flutter/material.dart';

/// Enum for button types to apply different styles
enum ButtonType {
  number,
  operator,
  function,
  equals,
  clear,
}

/// Model class representing a calculator button
class CalculatorButton {
  final String label;
  final String? value; // The actual value to use in calculations (if different from label)
  final ButtonType type;
  final Color? backgroundColor;
  final Color? textColor;
  final VoidCallback? onPressed;

  const CalculatorButton({
    required this.label,
    this.value,
    required this.type,
    this.backgroundColor,
    this.textColor,
    this.onPressed,
  });

  /// Returns the value to use in expressions (defaults to label if value is null)
  String get expressionValue => value ?? label;
}
