import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/transactions/controllers/multi_transfer_controller.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transfer_recipient.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

class MultiTransferProcessingStep extends StatelessWidget {
  final MultiTransferController controller;
  final VoidCallback? onRetryFailed;
  final VoidCallback? onComplete;
  final VoidCallback? onCancel;

  const MultiTransferProcessingStep({
    super.key,
    required this.controller,
    this.onRetryFailed,
    this.onComplete,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildRecipientsList(),
          const SizedBox(height: 24),
          _buildActionButtons(),
        ],
      ),
    );
  }

  // ========== Header with Summary ==========

  Widget _buildHeader() {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final total = controller.recipients.length;
        final completed = controller.recipients.where((r) =>
          r.status == TransferStatus.success || r.status == TransferStatus.failed
        ).length;
        final successful = controller.recipients.where((r) =>
          r.status == TransferStatus.success
        ).length;
        final failed = controller.recipients.where((r) =>
          r.status == TransferStatus.failed
        ).length;

        return Column(
          children: [
            Text(
              'Transferts en cours',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatChip('Total', total, AppColors.grey),
                _buildStatChip('Complétés', completed, AppColors.second),
                _buildStatChip('Réussis', successful, Colors.green),
                if (failed > 0) _buildStatChip('Échecs', failed, Colors.red),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ========== Recipients List ==========

  Widget _buildRecipientsList() {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: controller.recipients.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _buildRecipientCard(controller.recipients[index]);
          },
        );
      },
    );
  }

  Widget _buildRecipientCard(TransferRecipient recipient) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _buildStatusIcon(recipient.status),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipient.displayName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    recipient.phoneNumber,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (recipient.status == TransferStatus.failed &&
                      recipient.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        recipient.errorMessage!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.red,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${recipient.amount / 100} FCFA',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                if (recipient.transactionId != null)
                  Text(
                    '#${recipient.transactionId!.substring(0, 8)}...',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ========== Status Icon ==========

  Widget _buildStatusIcon(TransferStatus status) {
    switch (status) {
      case TransferStatus.pending:
        return const Icon(
          Icons.schedule,
          color: AppColors.grey,
          size: 32,
        );
      case TransferStatus.processing:
        return const SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.second),
          ),
        );
      case TransferStatus.success:
        return const Icon(
          Icons.check_circle,
          color: Colors.green,
          size: 32,
        );
      case TransferStatus.failed:
        return const Icon(
          Icons.error,
          color: Colors.red,
          size: 32,
        );
    }
  }

  // ========== Action Buttons ==========

  Widget _buildActionButtons() {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final allCompleted = controller.recipients.every(
          (r) => r.status == TransferStatus.success || r.status == TransferStatus.failed,
        );

        if (!allCompleted) {
          return const SizedBox.shrink();
        }

        final hasFailures = controller.recipients.any((r) => r.status == TransferStatus.failed);
        final allSuccess = controller.recipients.every((r) => r.status == TransferStatus.success);

        if (allSuccess) {
          return Center(
            child: ElevatedButton(
              onPressed: onComplete,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.second,
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
              ),
              child: const Text('OK'),
            ),
          );
        }

        if (hasFailures) {
          return Row(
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
                onPressed: onRetryFailed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.second,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(140, 50),
                ),
                child: const Text('Réessayer échecs'),
              ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
