import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:welloo_sdk/welloo_sdk.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: DemoWello());
  }
}

class DemoWello extends StatefulWidget {
  const DemoWello({super.key});

  @override
  State<DemoWello> createState() => _DemoWelloState();
}

class _DemoWelloState extends State<DemoWello> {
  WellooSdk? _wellooSdk;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initWellooSdk();
  }

  Future<void> _initWellooSdk() async {
    await WellooSdk.init();
    setState(() {
      _wellooSdk = WellooSdk();
      _isLoading = false;
    });
    log("Welloo SDK initialized");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Hello World!'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      _wellooSdk?.initDeposit(context: context);
                    },
                    child: const Text("Make new Deposit"),
                  ),
                ],
              ),
      ),
    );
  }
}
