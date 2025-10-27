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
                      _wellooSdk?.registerClientWallet(
                        accessToken:
                            "eyJhbGciOiJSUzI1NiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICJ3V1BYTi1wZXc0a2l1T0Y2SDBQaHBuUF96UUFrU3dMZVB3c1pfU0tfbWhnIn0.eyJleHAiOjE3NjE1NzU3NjEsImlhdCI6MTc2MTU3Mzk2MSwianRpIjoib25ydHJvOjEzZGUxMmY4LWRkMDYtNDk5YS1iNWE5LWMzOGY4M2Q5MWI5YSIsImlzcyI6Imh0dHBzOi8vYXV0aC1kZXYuZmluYXBheS5uZXQvcmVhbG1zL2ZpbmFwYXkiLCJhdWQiOiJhY2NvdW50Iiwic3ViIjoiMTZjYjYzMGMtMmNjNi00MWMwLThkZDMtNDkwYTBkMWQ4MTY1IiwidHlwIjoiQmVhcmVyIiwiYXpwIjoiZmluYXBheS1hcGkiLCJzaWQiOiIwMWVlMjEyZi02ZjRlLTRkYTMtOTBiOS1jNmU0MDA1ODg1ODUiLCJhY3IiOiIxIiwiYWxsb3dlZC1vcmlnaW5zIjpbIi8qIl0sInJlYWxtX2FjY2VzcyI6eyJyb2xlcyI6WyJkZWZhdWx0LXJvbGVzLWZpbmFwYXkiLCJvZmZsaW5lX2FjY2VzcyIsImRlbGV0ZV9zZXJ2aWNlIiwidW1hX2F1dGhvcml6YXRpb24iXX0sInJlc291cmNlX2FjY2VzcyI6eyJhY2NvdW50Ijp7InJvbGVzIjpbIm1hbmFnZS1hY2NvdW50IiwibWFuYWdlLWFjY291bnQtbGlua3MiLCJ2aWV3LXByb2ZpbGUiXX19LCJzY29wZSI6Im9wZW5pZCBwcm9maWxlIGVtYWlsIiwicGluX2NoYW5nZSI6ZmFsc2UsImVtYWlsX3ZlcmlmaWVkIjpmYWxzZSwiaWRfbWFyY2hhbmQiOiI2ODM2ZjUxZjE3ODBkZWExYmFiYTRjMzgiLCJncm91cHMiOlsiY2xpZW50Il0sInByZWZlcnJlZF91c2VybmFtZSI6IjA1NjQyNTY4NjQifQ.CcZdDNqw7b-KvWouyOzhIM6be5FODWyYNBrSy2kntIH17HXRm8DEaR92Y4AT9jYvz0u79yh3mQda2O-d45L5RuH0TB7g5YCCKA7Kf_iMwpQZ3pW7Cjoau27QvELkELnQLIuOLznuXVXWLppgP8_6USgRYwUoQDpO7F-cHT3-ll8zYZkGUTGdROOnv0jSFmuJdakyISfRfh66BkODBIRtFaKuvaBKOJlxU150JdKlLhhCh7DCVIjaxdTBhRoAbfJ_J-bna1POhhP0sB1ZAD90rYkOE6rqjTuQKn7u4YbvfeTAseKEVfQsi2JuoGp9HCy4li-CUGPFS5gteLM4QhPasQ",
                        refreshToken:
                            "eyJhbGciOiJIUzUxMiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICI1NzEwYzYwOC1jMmNiLTRhZDctYjU2Yi1kYmQ2NDMyZmJmOTMifQ.eyJleHAiOjE3OTMxMDk5NjEsImlhdCI6MTc2MTU3Mzk2MSwianRpIjoiYWE0MGRiMmItZjY4ZS00MmZlLWE3YjktNmNkOTNlZjY0YWZkIiwiaXNzIjoiaHR0cHM6Ly9hdXRoLWRldi5maW5hcGF5Lm5ldC9yZWFsbXMvZmluYXBheSIsImF1ZCI6Imh0dHBzOi8vYXV0aC1kZXYuZmluYXBheS5uZXQvcmVhbG1zL2ZpbmFwYXkiLCJzdWIiOiIxNmNiNjMwYy0yY2M2LTQxYzAtOGRkMy00OTBhMGQxZDgxNjUiLCJ0eXAiOiJSZWZyZXNoIiwiYXpwIjoiZmluYXBheS1hcGkiLCJzaWQiOiIwMWVlMjEyZi02ZjRlLTRkYTMtOTBiOS1jNmU0MDA1ODg1ODUiLCJzY29wZSI6Im9wZW5pZCB3ZWItb3JpZ2lucyBwcm9maWxlIGFjciBlbWFpbCByb2xlcyBiYXNpYyJ9.A7_S0DKn9jui7HLVxSi4aElxuxtQJhJDsxOYQGE8Dvd7u-Qz4d5JFNG5nx90kxQhqVPB3D9a3gq0dmcy-bOSKA",
                      );
                    },
                    child: const Text("Authentification"),
                  ),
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
