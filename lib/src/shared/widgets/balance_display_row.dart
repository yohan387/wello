import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

/// Widget pour afficher le solde avec possibilité de le masquer/afficher
class BalanceDisplayRow extends StatefulWidget {
  final String label;
  final String value;

  const BalanceDisplayRow({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  State<BalanceDisplayRow> createState() => _BalanceDisplayRowState();
}

class _BalanceDisplayRowState extends State<BalanceDisplayRow> {
  bool _isVisible = false;

  void _toggleVisibility() {
    setState(() {
      _isVisible = !_isVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 4,
      children: [
        Text(
          widget.label,
          style: const TextStyle(color: AppColors.black, fontSize: 12),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isVisible ? widget.value : "••••••••",
              style: const TextStyle(
                color: AppColors.second,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _toggleVisibility,
              child: Icon(
                _isVisible ? Icons.visibility_off : Icons.visibility,
                color: AppColors.second,
                size: 20,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
