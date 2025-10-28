import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:welloo_sdk/welloo_sdk.dart';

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

  // Sample tokens for testing
  final _accessToken =
      "eyJhbGciOiJSUzI1NiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICJ3V1BYTi1wZXc0a2l1T0Y2SDBQaHBuUF96UUFrU3dMZVB3c1pfU0tfbWhnIn0";

  final _refreshToken = "eyJhbGciOiJIUzUxMiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICI1NzEwYzYwOC1jMmNiLTRhZDctYjU2Yi1k";

  bool _isRegistered = false;
  Wallet? _wallet;

  @override
  void initState() {
    super.initState();
    _checkRegistration();
  }

  Future<void> _checkRegistration() async {
    final registered = await _sdk.isUserRegistered();
    final wallet = await _sdk.getCurrentWallet();
    setState(() {
      _isRegistered = registered;
      _wallet = wallet;
    });
  }

  Future<void> _handleRegister() async {
    try {
      log("Registering client...");
      final success = await _sdk.registerClient(
        accessToken: _accessToken,
        refreshToken: _refreshToken,
      );

      if (success) {
        await _checkRegistration();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registered! Phone: ${_wallet?.telephone}')),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration failed')),
        );
      }
    } catch (e) {
      log("Error during registration: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _handleDeposit() async {
    if (!_isRegistered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please register first')),
      );
      return;
    }

    try {
      log("Starting deposit transaction...");
      final result = await _sdk.initDeposit(context: context);
      log("Deposit result: ${result.status}");

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deposit: ${result.status}')),
      );
    } catch (e) {
      log("Error during deposit: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // Withdraw functionality has been removed from the SDK

  Future<void> _handlePayment() async {
    if (!_isRegistered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please register first')),
      );
      return;
    }

    try {
      log("Starting payment transaction...");
      final result = await _sdk.initPayment(
        context: context,
        merchantId: 'MERCHANT_123', // Example merchant ID
      );
      log("Payment result: ${result.status}");

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment: ${result.status}')),
      );
    } catch (e) {
      log("Error during payment: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _handleTransfer() async {
    if (!_isRegistered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please register first')),
      );
      return;
    }

    try {
      log("Starting transfer transaction...");
      final result = await _sdk.initTransfer(context: context);
      log("Transfer result: ${result.status}");

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Transfer: ${result.status}')),
      );
    } catch (e) {
      log("Error during transfer: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _handleLogout() async {
    try {
      await _sdk.logout();
      await _checkRegistration();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logged out')),
      );
    } catch (e) {
      log("Error during logout: $e");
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
              Text(_isRegistered
                  ? 'Registered: ${_wallet?.telephone}'
                  : 'Not registered'),
              const SizedBox(height: 40),
              if (!_isRegistered)
                ElevatedButton.icon(
                  onPressed: _handleRegister,
                  icon: const Icon(Icons.person_add),
                  label: const Text("Register Client"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                  ),
                ),
              if (_isRegistered) ...[
                ElevatedButton.icon(
                  onPressed: _handleDeposit,
                  icon: const Icon(Icons.add_circle),
                  label: const Text("Make Deposit"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _handlePayment,
                  icon: const Icon(Icons.payment),
                  label: const Text("Make Payment"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _handleTransfer,
                  icon: const Icon(Icons.send),
                  label: const Text("Make Transfer"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _handleLogout,
                  icon: const Icon(Icons.logout),
                  label: const Text("Logout"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
              const SizedBox(height: 40),
              const Text(
                'Transaction Types: Deposit, Payment, Transfer',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              const Text(
                'Providers: Wave, MTN, Orange, Moov',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
