import 'package:flutter/material.dart';

class DepositAmountPage extends StatelessWidget {
  final void Function(int) setSentAmount;
  const DepositAmountPage({super.key, required this.setSentAmount});

  @override
  Widget build(BuildContext context) {
    return Text("Montant dépot");
  }
}
