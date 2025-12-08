import 'package:flutter/material.dart';

/// Reusable calculator button widget
class CalcButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? textColor;
  final double? fontSize;
  final int flex;

  const CalcButton({
    Key? key,
    required this.label,
    required this.onTap,
    this.backgroundColor,
    this.textColor,
    this.fontSize,
    this.flex = 1,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(1.0),
        child: Material(
          elevation: 2,
          shadowColor: Colors.black26,
          color: backgroundColor ?? Colors.grey[300],
          borderRadius: BorderRadius.circular(70),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(70),
            splashColor: Colors.white24,
            highlightColor: Colors.white10,
            child: Container(
              height: 68,
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: fontSize ?? 28,
                  fontWeight: FontWeight.w600,
                  color: textColor ?? Colors.black87,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
