import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_controller.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

class ProcessingStep extends StatelessWidget {
  final TransactionController controller;
  final VoidCallback? onRetry;
  final VoidCallback? onComplete;
  final VoidCallback? onCancel;

  const ProcessingStep({
    super.key,
    required this.controller,
    this.onRetry,
    this.onComplete,
    this.onCancel,
  });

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
              Text('Traitement de votre transaction...'),
            ],
          );
        }

        if (state is TransactionSuccess) {
          final result = state.result;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 64),
              const SizedBox(height: 16),
              const Text(
                textAlign: TextAlign.center,
                'Transaction réussie !',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Transaction ID: ${result.transactionId}',
                textAlign: TextAlign.center,
              ),
              Text(
                'Statut: ${result.status.name}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onComplete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mainVariant2,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(200, 50),
                ),
                child: const Text('OK'),
              ),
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
              Text(
                state.message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(140, 50),
                    ),
                    child: const Text('Annuler'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mainVariant2,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(140, 50),
                    ),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            ],
          );
        }

        return const Column(children: [Text('Preparing transaction...')]);
      },
    );
  }
}
