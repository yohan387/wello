import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/common/interfaces/provider_meta_data.dart';

class DepositProviderSelectorPage extends StatefulWidget {
  final Function(ProviderMetaData) setProvider;
  const DepositProviderSelectorPage({super.key, required this.setProvider});

  @override
  State<DepositProviderSelectorPage> createState() =>
      _DepositProviderSelectorPageState();
}

class _DepositProviderSelectorPageState
    extends State<DepositProviderSelectorPage> {
  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
