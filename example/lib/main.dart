import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:welloo_sdk/welloo_sdk.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WellooSdk.init(mockMode: true);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Welloo SDK V2 Demo',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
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
      "eyJhbGciOiJSUzI1NiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICJ3V1BYTi1wZXc0a2l1T0Y2SDBQaHBuUF96UUFrU3dMZVB3c1pfU0tfbWhnIn0.eyJleHAiOjE3NjE4NDQwNjcsImlhdCI6MTc2MTg0MjI2NywianRpIjoib25ydHJvOjE1ODg5NmE5LTFiM2UtNDIyNC1hYjZkLTQwNjdiYTU1OTM4ZCIsImlzcyI6Imh0dHBzOi8vYXV0aC1kZXYuZmluYXBheS5uZXQvcmVhbG1zL2ZpbmFwYXkiLCJhdWQiOiJhY2NvdW50Iiwic3ViIjoiMTZjYjYzMGMtMmNjNi00MWMwLThkZDMtNDkwYTBkMWQ4MTY1IiwidHlwIjoiQmVhcmVyIiwiYXpwIjoiZmluYXBheS1hcGkiLCJzaWQiOiI2MjBjMGU3MC05MzExLTQ2NjQtYmRhMS0wNzRjNjhlZGUxNDMiLCJhY3IiOiIxIiwiYWxsb3dlZC1vcmlnaW5zIjpbIi8qIl0sInJlYWxtX2FjY2VzcyI6eyJyb2xlcyI6WyJkZWZhdWx0LXJvbGVzLWZpbmFwYXkiLCJvZmZsaW5lX2FjY2VzcyIsImRlbGV0ZV9zZXJ2aWNlIiwidW1hX2F1dGhvcml6YXRpb24iXX0sInJlc291cmNlX2FjY2VzcyI6eyJhY2NvdW50Ijp7InJvbGVzIjpbIm1hbmFnZS1hY2NvdW50IiwibWFuYWdlLWFjY291bnQtbGlua3MiLCJ2aWV3LXByb2ZpbGUiXX19LCJzY29wZSI6Im9wZW5pZCBwcm9maWxlIGVtYWlsIiwicGluX2NoYW5nZSI6ZmFsc2UsImVtYWlsX3ZlcmlmaWVkIjpmYWxzZSwiaWRfbWFyY2hhbmQiOiI2ODM2ZjUxZjE3ODBkZWExYmFiYTRjMzgiLCJncm91cHMiOlsiY2xpZW50Il0sInByZWZlcnJlZF91c2VybmFtZSI6IjA1NjQyNTY4NjQifQ.GbpSu2Px7pTszMfrFeLHWemH1suAh7r2dt0X297Zwr9uNUjmPE8SOLYLtlBkxAPAa4u1HFlEK4dJlbznfWDYZBJ6vmkkCWALTVeCTxT9ohKldGVSD8Nglct3tZYtj1QgVzfp_1lcWxmUiQt4a4G5wz_nsPTZvAw5vIpaxoLOwXOMOro5_tqSx5F34Cfhm8sDmy47_AMpHlS2ob19kNGMe2-QVb6st0vaHI7k2uTMx-2TxwTMaXH-5S7m5iJuNevKok7d-zP1paIJAmO_aZYstlaYHYLFDavgvfkpjbngztucKzASE4FB_d1vUGFjZJj21UJ5WrWIjRrR7XmTDKysKg";

  final _refreshToken =
      "eyJhbGciOiJIUzUxMiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICI1NzEwYzYwOC1jMmNiLTRhZDctYjU2Yi1kYmQ2NDMyZmJmOTMifQ.eyJleHAiOjE3OTMzNzgyNjYsImlhdCI6MTc2MTg0MjI2NywianRpIjoiYTVlYzA3N2QtNjBkZC00M2ZjLThlNjctMDZiZDE3MDFhN2M1IiwiaXNzIjoiaHR0cHM6Ly9hdXRoLWRldi5maW5hcGF5Lm5ldC9yZWFsbXMvZmluYXBheSIsImF1ZCI6Imh0dHBzOi8vYXV0aC1kZXYuZmluYXBheS5uZXQvcmVhbG1zL2ZpbmFwYXkiLCJzdWIiOiIxNmNiNjMwYy0yY2M2LTQxYzAtOGRkMy00OTBhMGQxZDgxNjUiLCJ0eXAiOiJSZWZyZXNoIiwiYXpwIjoiZmluYXBheS1hcGkiLCJzaWQiOiI2MjBjMGU3MC05MzExLTQ2NjQtYmRhMS0wNzRjNjhlZGUxNDMiLCJzY29wZSI6Im9wZW5pZCB3ZWItb3JpZ2lucyBwcm9maWxlIGFjciBlbWFpbCByb2xlcyBiYXNpYyJ9.ON3J4pH4_XnRo5JpPSIknKz-yUaInjTwndO34KtORVktotQQOY57BfH2H1_OLk3xcvYlY8hzYHIeM0xHON9vHA";

  bool _isRegistered = false;
  Wallet? _wallet;

  @override
  void initState() {
    super.initState();
    _checkRegistration();
  }

  Future<void> _checkRegistration() async {
    final registeredResult = await _sdk.isUserRegistered();
    final walletResult = await _sdk.getCurrentWallet();
    setState(() {
      _isRegistered = registeredResult.success ? (registeredResult.data ?? false) : false;
      _wallet = walletResult.success ? walletResult.data : null;
    });
  }

  Future<void> _handleRegister() async {
    try {
      log("Registering client...");
      final result = await _sdk.registerClient(
        accessToken: _accessToken,
        refreshToken: _refreshToken,
      );

      if (result.success) {
        await _checkRegistration();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registered! Phone: ${_wallet?.telephone}')),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: ${result.error}')),
        );
      }
    } catch (e) {
      log("Error during registration: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _handleDeposit() async {
    if (!_isRegistered) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please register first')));
      return;
    }

    try {
      log("Starting deposit transaction...");
      final result = await _sdk.initDeposit(context: context);
      log("Deposit result: ${result.status}");

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Deposit: ${result.status}')));
    } catch (e) {
      log("Error during deposit: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // Withdraw functionality has been removed from the SDK

  Future<void> _handlePayment() async {
    if (!_isRegistered) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please register first')));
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Payment: ${result.status}')));
    } catch (e) {
      log("Error during payment: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _handleTransfer() async {
    if (!_isRegistered) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please register first')));
      return;
    }

    try {
      log("Starting transfer transaction...");
      final result = await _sdk.initTransfer(context: context);
      log("Transfer result: ${result.status}");

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Transfer: ${result.status}')));
    } catch (e) {
      log("Error during transfer: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _handleLogout() async {
    try {
      await _sdk.logout();
      await _checkRegistration();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Logged out')));
    } catch (e) {
      log("Error during logout: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welloo SDK V2 Demo')),
      backgroundColor: Colors.white,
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
              Text(
                _isRegistered
                    ? 'Registered: ${_wallet?.telephone}'
                    : 'Not registered',
              ),
              const SizedBox(height: 40),
              if (!_isRegistered)
                ElevatedButton.icon(
                  onPressed: _handleRegister,
                  icon: const Icon(Icons.person_add),
                  label: const Text("Enregistrer Client"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                  ),
                ),
              if (_isRegistered) ...[
                ElevatedButton.icon(
                  onPressed: _handleDeposit,
                  icon: const Icon(Icons.add_circle),
                  label: const Text("Dépôt"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _handleTransfer,
                  icon: const Icon(Icons.send),
                  label: const Text("Transfert"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _handlePayment,
                  icon: const Icon(Icons.payment),
                  label: const Text("Paiement"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                  ),
                ),

                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _handleLogout,
                  icon: const Icon(Icons.logout),
                  label: const Text("Déconnexion"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                  ),
                ),
              ],
              const SizedBox(height: 40),
              const Text(
                'Types de transaction: Dépôt, Paiement, Transfert',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              const Text(
                'Opérateurs: Wello, Wave',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
