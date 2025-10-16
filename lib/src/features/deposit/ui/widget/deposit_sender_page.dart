import 'package:flutter/material.dart';

class DepositSenderPage extends StatefulWidget {
  final void Function(String) setSenderPhoneNumber;
  const DepositSenderPage({super.key, required this.setSenderPhoneNumber});

  @override
  State<DepositSenderPage> createState() => _DepositSenderPageState();
}

class _DepositSenderPageState extends State<DepositSenderPage> {
  @override
  Widget build(BuildContext context) {
    return Text("Numéro de dépot");
  }
}
