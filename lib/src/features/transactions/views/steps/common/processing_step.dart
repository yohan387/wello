import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_controller.dart';

class ProcessingStep extends StatelessWidget {
  final TransactionController controller;

  const ProcessingStep({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final state = controller.state;

        if (state is TransactionProcessing) {
          return const Column(
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Processing your transaction...'),
            ],
          );
        }

        if (state is TransactionSuccess) {
          final result = state.result;
          return Column(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Transaction Successful!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('Transaction ID: ${result.transactionId}'),
              Text('Status: ${result.status.name}'),
            ],
          );
        }

        if (state is TransactionError) {
          return Column(
            children: [
              const Icon(Icons.error, color: Colors.red, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Transaction Failed',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 8),
              Text(state.message, textAlign: TextAlign.center),
            ],
          );
        }

        return const Column(
          children: [
            Text(
              'Preparing transaction...',
            ),
          ],
        );
      },
    );
  }
}
