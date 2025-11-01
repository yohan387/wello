import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/transactions/controllers/transaction_controller.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

/// Step for displaying transaction summary before processing
class SummaryStep extends StatelessWidget {
  final TransactionController controller;
  final VoidCallback onConfirm;

  const SummaryStep({
    super.key,
    required this.controller,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final provider = controller.selectedProvider;
    final hasMultipleContacts = controller.selectedContacts.length > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Text(
          'Vérifiez les détails de votre transaction',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 24),

        // Provider info
        _buildSectionCard(
          title: 'Fournisseur',
          icon: Icons.business,
          children: [_buildInfoRow('Nom', provider?.displayName ?? '-')],
        ),

        const SizedBox(height: 16),

        // Recipients info
        _buildSectionCard(
          title: hasMultipleContacts ? 'Destinataires' : 'Destinataire',
          icon: Icons.people,
          children: [
            if (!hasMultipleContacts) ...[
              _buildInfoRow('Numéro', controller.phoneNumber ?? '-'),
              if (controller.amount != null)
                _buildInfoRow(
                  'Montant',
                  '${controller.amount! / 100} FCFA',
                  isBold: true,
                ),
            ] else ...[
              _buildInfoRow(
                'Nombre de destinataires',
                '${controller.selectedContacts.length}',
              ),
              const SizedBox(height: 12),
              ...controller.selectedContacts.map((contact) {
                final amount = controller.getContactAmount(contact.phoneNumber);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.second,
                        radius: 16,
                        child: Text(
                          contact.initials,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              contact.displayName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              contact.phoneNumber,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        amount != null ? '${amount / 100} FCFA' : '-',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.second,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),

        const SizedBox(height: 16),

        // Cost summary
        if (provider != null) ...[
          _buildCostSummaryCard(provider, hasMultipleContacts),
        ],

        const SizedBox(height: 24),

        // Confirm button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onConfirm,
            icon: const Icon(Icons.check_circle),
            label: const Text('Finaliser la transaction'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.second,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.second, size: 24),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildCostSummaryCard(provider, bool hasMultipleContacts) {
    int totalAmount = 0;
    int numberOfRecipients = 1;

    if (hasMultipleContacts) {
      numberOfRecipients = controller.selectedContacts.length;
      for (final contact in controller.selectedContacts) {
        final amount = controller.getContactAmount(contact.phoneNumber);
        if (amount != null) {
          totalAmount += amount;
        }
      }
    } else {
      totalAmount = controller.amount ?? 0;
    }

    final totalFees = provider.fees * numberOfRecipients;
    final grandTotal = (totalAmount / 100) + totalFees;

    return Card(
      elevation: 2,
      color: AppColors.lightBlue,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.receipt_long,
                  color: AppColors.second,
                  size: 24,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Coût total',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.second,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'Montant ${hasMultipleContacts ? 'total' : ''}',
              '${totalAmount / 100} FCFA',
            ),
            _buildInfoRow(
              'Frais${hasMultipleContacts ? ' ($numberOfRecipients × ${provider.fees} FCFA)' : ''}',
              '$totalFees FCFA',
            ),
            if (provider.usePercentageForCommission)
              _buildInfoRow('Commission', '${provider.commission}%'),
            const Divider(height: 24),
            _buildInfoRow(
              'Total à payer',
              '${grandTotal.toStringAsFixed(2)} FCFA',
              isBold: true,
              valueColor: AppColors.mainVariant2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
