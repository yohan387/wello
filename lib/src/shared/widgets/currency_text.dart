import 'package:flutter/material.dart';

/// Widget to display currency "F CFA" with custom styling
///
/// - "F" and "C" are displayed in uppercase and full size
/// - "fa" is displayed in half size and positioned at the bottom
///
/// Example: F Cfa (where "fa" is smaller and lower)
class CurrencyText extends StatelessWidget {
  final double fontSize;
  final Color? color;
  final FontWeight? fontWeight;

  const CurrencyText({
    super.key,
    this.fontSize = 14,
    this.color,
    this.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = color ?? Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black;

    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          color: textColor,
          fontWeight: fontWeight,
        ),
        children: [
          // "F" in full size
          TextSpan(
            text: 'F ',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: fontWeight,
            ),
          ),
          // "C" in full size
          TextSpan(
            text: 'C',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: fontWeight,
            ),
          ),
          // "fa" in half size, positioned at bottom
          WidgetSpan(
            alignment: PlaceholderAlignment.bottom,
            baseline: TextBaseline.alphabetic,
            child: Transform.translate(
              offset: const Offset(0, -1), // Shift down slightly
              child: Text(
                'fa',
                style: TextStyle(
                  fontSize: fontSize * 0.5, // Half size
                  color: textColor,
                  fontWeight: fontWeight,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget to display a formatted amount with currency
///
/// Combines formatted amount with CurrencyText widget
///
/// Example: "1 000 F CFA" (with "fa" smaller and lower)
class FormattedAmountText extends StatelessWidget {
  final String formattedAmount;
  final double fontSize;
  final Color? color;
  final FontWeight? fontWeight;

  const FormattedAmountText({
    super.key,
    required this.formattedAmount,
    this.fontSize = 14,
    this.color,
    this.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = color ?? Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          formattedAmount,
          style: TextStyle(
            fontSize: fontSize,
            color: textColor,
            fontWeight: fontWeight,
          ),
        ),
        const SizedBox(width: 4),
        CurrencyText(
          fontSize: fontSize,
          color: textColor,
          fontWeight: fontWeight,
        ),
      ],
    );
  }
}
