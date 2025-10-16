import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/common/others/enums.dart';

class DepositProcessingPage extends StatefulWidget {
  final void Function(TransactionStatus) setTransactionStatus;
  const DepositProcessingPage({super.key, required this.setTransactionStatus});

  @override
  State<DepositProcessingPage> createState() => _DepositProcessingPageState();
}

class _DepositProcessingPageState extends State<DepositProcessingPage> {
  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
