import 'package:flutter/material.dart';

/// Calculator display widget showing the expression and result
class CalculatorDisplay extends StatelessWidget {
  final String expression;
  final String result;

  const CalculatorDisplay({
    Key? key,
    required this.expression,
    required this.result,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Input expression (top, smaller, less visible)
          Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              expression.isEmpty ? '0' : expression,
              style: TextStyle(
                fontSize: 24,
                color: Colors.grey[500],
                fontWeight: FontWeight.w300,
                letterSpacing: 0.5,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
            ),
          ),
          // Live output (bottom, larger, more prominent)
          Container(
            alignment: Alignment.centerRight,
            child: Text(
              result,
              style: TextStyle(
                fontSize: 56,
                color: Colors.grey[900],
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
