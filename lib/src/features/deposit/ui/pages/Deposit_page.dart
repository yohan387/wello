import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/common/entities/client.dart';
import 'package:welloo_sdk/src/common/entities/transaction_type.dart';
import 'package:welloo_sdk/src/common/entities/wallet.dart';
import 'package:welloo_sdk/src/common/interfaces/provider_meta_data.dart';
import 'package:welloo_sdk/src/common/others/enums.dart';
import 'package:welloo_sdk/src/features/deposit/ui/widget/deposit_amount_page.dart';
import 'package:welloo_sdk/src/features/deposit/ui/widget/deposit_processing_page.dart';
import 'package:welloo_sdk/src/features/deposit/ui/widget/deposit_provider_selector_page.dart';
import 'package:welloo_sdk/src/features/deposit/ui/widget/deposit_sender_page.dart';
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
    id: "",
    isPublicWallet: true,
    client: Client(
      lastName: "lastName",
      firstNames: "firstNames",
      iskYCStatusOk: true,
    ),
  );
  int _currentPageIndex = 0;
  final List<String> _stepsLabels = [
    "Choisissez un opérateur",
    "Indiquez l'expéditeur",
    'Indiquez le montant',
    "Traitement de la transaction",
  ];
  final PageController _pageController = PageController();
  ProviderMetaData? _selectedProvider;
  String? _senderPhoneNumber;
  int? _sentAmount;
  TransactionStatus? _depositStatus;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  void setProvider(ProviderMetaData provider) {
    setState(() {
      _selectedProvider = provider;
    });
  }

  void setSenderPhoneNumber(String phoneNumber) {
    setState(() {
      _senderPhoneNumber = phoneNumber;
    });
  }

  void setSentAmount(int sentAmount) {
    setState(() {
      _sentAmount = sentAmount;
    });
  }

  void setTransactionStatus(TransactionStatus status) {
    setState(() {
      _depositStatus = status;
    });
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
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) {
                setState(() {
                  _currentPageIndex = index;
                });
              },
              children: [
                DepositProviderSelectorPage(setProvider: setProvider),
                DepositSenderPage(setSenderPhoneNumber: setSenderPhoneNumber),
                DepositAmountPage(setSentAmount: setSentAmount),
                DepositProcessingPage(
                  setTransactionStatus: setTransactionStatus,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
