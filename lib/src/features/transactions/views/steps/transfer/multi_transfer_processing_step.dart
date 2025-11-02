import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/multi_transfer_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transfer_recipient.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/extensions/formatting_extensions.dart';
import 'package:welloo_sdk/src/shared/widgets/currency_text.dart';

class MultiTransferProcessingStep extends StatelessWidget {
  final MultiTransferCubit cubit;
  final VoidCallback? onRetryFailed;
  final VoidCallback? onComplete;
  final VoidCallback? onCancel;

  const MultiTransferProcessingStep({
    super.key,
    required this.cubit,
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
        borderRadius: BorderRadius.circular(24),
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
    return BlocBuilder<MultiTransferCubit, MultiTransferState>(
      bloc: cubit,
      builder: (context, state) {
        final total = cubit.recipients.length;
        final completed = cubit.recipients
            .where(
              (r) =>
                  r.status == TransferStatus.success ||
                  r.status == TransferStatus.failed,
            )
            .length;
        final successful = cubit.recipients
            .where((r) => r.status == TransferStatus.success)
            .length;
        final failed = cubit.recipients
            .where((r) => r.status == TransferStatus.failed)
            .length;

        return Column(
          children: [
            Text(
              'Transferts en cours',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatChip('Total', total, AppColors.grey),
                _buildStatChip('Terminés', completed, AppColors.second),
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
          Text(label, style: TextStyle(fontSize: 10, color: color)),
        ],
      ),
    );
  }

  // ========== Recipients List ==========

  Widget _buildRecipientsList() {
    return BlocBuilder<MultiTransferCubit, MultiTransferState>(
      bloc: cubit,
      builder: (context, state) {
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cubit.recipients.length,

          itemBuilder: (context, index) {
            return _buildRecipientCard(cubit.recipients[index]);
          },
        );
      },
    );
  }

  Widget _buildRecipientCard(TransferRecipient recipient) {
    return Card(
      elevation: 0.4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppColors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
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
                        recipient.phoneNumber.formatPhoneNumber(),
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),

                FormattedAmountText(
                  formattedAmount: recipient.amount.formatAmount(),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                const SizedBox(width: 4),
                _buildStatusIcon(recipient.status),
              ],
            ),
            Row(
              children: [
                if (recipient.status == TransferStatus.failed &&
                    recipient.errorMessage != null)
                  Expanded(
                    child: Padding(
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
        return const Icon(Icons.schedule, color: AppColors.grey, size: 16);
      case TransferStatus.processing:
        return const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.second),
          ),
        );
      case TransferStatus.success:
        return const Icon(Icons.check_circle, color: Colors.green, size: 16);
      case TransferStatus.failed:
        return const Icon(Icons.error, color: Colors.red, size: 16);
    }
  }

  // ========== Action Buttons ==========

  Widget _buildActionButtons() {
    return BlocBuilder<MultiTransferCubit, MultiTransferState>(
      bloc: cubit,
      builder: (context, state) {
        final allCompleted = cubit.recipients.every(
          (r) =>
              r.status == TransferStatus.success ||
              r.status == TransferStatus.failed,
        );

        if (!allCompleted) {
          return const SizedBox.shrink();
        }

        final hasFailures = cubit.recipients.any(
          (r) => r.status == TransferStatus.failed,
        );
        final allSuccess = cubit.recipients.every(
          (r) => r.status == TransferStatus.success,
        );

        if (allSuccess) {
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onComplete,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mainVariant2,
                foregroundColor: Colors.white,
                minimumSize: const Size(192, 50),
              ),
              child: const Text('OK'),
            ),
          );
        }

        if (hasFailures) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onRetryFailed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.second,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size(192, 50),
                  ),
                  child: const Text('Réessayer échecs'),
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
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
