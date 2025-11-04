import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_processing/transaction_processing_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

class ProcessingStep extends StatelessWidget {
  final TransactionProcessingCubit cubit;
  final VoidCallback? onRetry;
  final VoidCallback? onComplete;
  final VoidCallback? onCancel;

  const ProcessingStep({
    super.key,
    required this.cubit,
    this.onRetry,
    this.onComplete,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransactionProcessingCubit, TransactionProcessingState>(
      bloc: cubit,
      builder: (context, state) {

        if (state is Processing) {
          return const Column(
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Traitement de votre transaction...'),
            ],
          );
        }

        if (state is ProcessingSuccess) {
          final result = state.result;

          if (result.status == TransactionStatus.inProgress) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.hourglass_empty, color: Colors.orange, size: 64),
                const SizedBox(height: 16),
                const Text(
                  textAlign: TextAlign.center,
                  'Transaction en cours',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Transaction ID: ${result.transactionId}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Finalisez le paiement dans l\'application Wave',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Une fois terminé, revenez à cette application pour vérifier le statut',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => onComplete?.call(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.mainVariant2,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(200, 50),
                  ),
                  child: const Text('Terminer'),
                ),
              ],
            );
          }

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

        if (state is ProcessingError) {
          return Column(
            children: [
              const Icon(Icons.error, color: Colors.red, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Transaction échouée',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(state.message, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 12,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onRetry,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.second,
                        foregroundColor: AppColors.white,
                        minimumSize: const Size(192, 50),
                      ),
                      child: const Text('Réessayer'),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(192, 50),
                        foregroundColor: AppColors.second,
                      ),
                      child: const Text('Annuler'),
                    ),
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
