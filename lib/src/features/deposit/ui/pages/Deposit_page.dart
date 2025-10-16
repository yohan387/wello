import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/common/entities/transaction_type.dart';
import 'package:welloo_sdk/src/common/entities/wallet.dart';
import 'package:welloo_sdk/src/main_content_app_bar.dart';

class DepositPage extends StatefulWidget {
  const DepositPage({super.key});

  @override
  State<DepositPage> createState() => _DepositPageState();
}

class _DepositPageState extends State<DepositPage> {
  final Wallet _wallet = Wallet(
    phoneNumber: "0564256864",
    balance: 100,
    currency: "F CFA",
  );
  final int _currentPageIndex = 0;
  final List<String> _stepsLabels = [
    "Choisissez un opérateur",
    "Indiquez l'expéditeur",
    'Indiquez le montant',
    "Traitement de la transaction",
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        transactionType: DepositType(),
        wallet: _wallet,
        stepsLabels: _stepsLabels,
        currentPageIndex: _currentPageIndex,
      ),
      body: const Center(child: Text('Deposit Functionality Here')),
    );
  }
}
