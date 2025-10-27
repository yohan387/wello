import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:welloo_sdk/welloo_sdk_v2.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WellooSdk.init();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Welloo SDK V2 Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const DemoWello(),
    );
  }
}

class DemoWello extends StatefulWidget {
  const DemoWello({super.key});

  @override
  State<DemoWello> createState() => _DemoWelloState();
}

class _DemoWelloState extends State<DemoWello> {
  final _sdk = WellooSdk();

  // Sample access token for testing
  final _accessToken =
      "eyJhbGciOiJSUzI1NiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICJ3V1BYTi1wZXc0a2l1T0Y2SDBQaHBuUF96UUFrU3dMZVB3c1pfU0tfbWhnIn0.eyJleHAiOjE3NjE1NzU3NjEsImlhdCI6MTc2MTU3Mzk2MSwianRpIjoib25ydHJvOjEzZGUxMmY4LWRkMDYtNDk5YS1iNWE5LWMzOGY4M2Q5MWI5YSIsImlzcyI6Imh0dHBzOi8vYXV0aC1kZXYuZmluYXBheS5uZXQvcmVhbG1zL2ZpbmFwYXkiLCJhdWQiOiJhY2NvdW50Iiwic3ViIjoiMTZjYjYzMGMtMmNjNi00MWMwLThkZDMtNDkwYTBkMWQ4MTY1IiwidHlwIjoiQmVhcmVyIiwiYXpwIjoiZmluYXBheS1hcGkiLCJzaWQiOiIwMWVlMjEyZi02ZjRlLTRkYTMtOTBiOS1jNmU0MDA1ODg1ODUiLCJhY3IiOiIxIiwiYWxsb3dlZC1vcmlnaW5zIjpbIi8qIl0sInJlYWxtX2FjY2VzcyI6eyJyb2xlcyI6WyJkZWZhdWx0LXJvbGVzLWZpbmFwYXkiLCJvZmZsaW5lX2FjY2VzcyIsImRlbGV0ZV9zZXJ2aWNlIiwidW1hX2F1dGhvcml6YXRpb24iXX0sInJlc291cmNlX2FjY2VzcyI6eyJhY2NvdW50Ijp7InJvbGVzIjpbIm1hbmFnZS1hY2NvdW50IiwibWFuYWdlLWFjY291bnQtbGlua3MiLCJ2aWV3LXByb2ZpbGUiXX19LCJzY29wZSI6Im9wZW5pZCBwcm9maWxlIGVtYWlsIiwicGluX2NoYW5nZSI6ZmFsc2UsImVtYWlsX3ZlcmlmaWVkIjpmYWxzZSwiaWRfbWFyY2hhbmQiOiI2ODM2ZjUxZjE3ODBkZWExYmFiYTRjMzgiLCJncm91cHMiOlsiY2xpZW50Il0sInByZWZlcnJlZF91c2VybmFtZSI6IjA1NjQyNTY4NjQifQ.CcZdDNqw7b-KvWouyOzhIM6be5FODWyYNBrSy2kntIH17HXRm8DEaR92Y4AT9jYvz0u79yh3mQda2O-d45L5RuH0TB7g5YCCKA7Kf_iMwpQZ3pW7Cjoau27QvELkELnQLIuOLznuXVXWLppgP8_6USgRYwUoQDpO7F-cHT3-ll8zYZkGUTGdROOnv0jSFmuJdakyISfRfh66BkODBIRtFaKuvaBKOJlxU150JdKlLhhCh7DCVIjaxdTBhRoAbfJ_J-bna1POhhP0sB1ZAD90rYkOE6rqjTuQKn7u4YbvfeTAseKEVfQsi2JuoGp9HCy4li-CUGPFS5gteLM4QhPasQ";

  Future<void> _handleDeposit() async {
    try {
      log("Starting deposit transaction...");
      final result = await _sdk.initDeposit(
        context: context,
        receiverPhoneNumber: '0564256864', // Wallet phone number
        accessToken: _accessToken,
      );

      log("Deposit result: ${result.status}");

      if (!mounted) return;

      // Handle different result types
      if (result is WaveDepositResult) {
        log("Wave deposit - Launch URL: ${result.launchUrl}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Wave deposit initiated: ${result.transactionId}'),
          ),
        );
      } else if (result is MtnDepositResult) {
        log("MTN deposit - USSD: ${result.ussdCode}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('MTN deposit - Dial: ${result.ussdCode}')),
        );
      }
    } catch (e) {
      log("Error during deposit: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _handleWithdraw() async {
    try {
      log("Starting withdraw transaction...");
      final result = await _sdk.initWithdraw(
        context: context,
        senderPhoneNumber: '0564256864',
        accessToken: _accessToken,
      );

      log("Withdraw result: ${result.status}");

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Withdraw result: ${result.status}')),
      );
    } catch (e) {
      log("Error during withdraw: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welloo SDK V2 Demo')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Welloo SDK V2',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text('MVC Architecture with Multi-Provider Support'),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: _handleDeposit,
                icon: const Icon(Icons.add_circle),
                label: const Text("Make Deposit"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 50),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _handleWithdraw,
                icon: const Icon(Icons.remove_circle),
                label: const Text("Make Withdraw"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 50),
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Supports: Wave, MTN, Orange, Moov',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
