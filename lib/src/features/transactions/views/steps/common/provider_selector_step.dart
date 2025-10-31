import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_controller.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

class ProviderSelectorStep extends StatelessWidget {
  final TransactionController controller;
  final VoidCallback? onProviderSelected;

  const ProviderSelectorStep({
    super.key,
    required this.controller,
    this.onProviderSelected,
  });

  @override
  Widget build(BuildContext context) {
    final state = controller.state;

    if (state is TransactionLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is TransactionError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              (state).message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            IconButton(
              icon: const Icon(Icons.refresh, size: 32),
              color: AppColors.mainVariant2,
              onPressed: () {
                controller.refreshProviders();
              },
              tooltip: 'Réessayer',
            ),
          ],
        ),
      );
    }

    if (state is TransactionProvidersLoaded) {
      final providers = state.providers;

      if (providers.isEmpty) {
        return const Center(child: Text('Aucun fournisseur disponible.'));
      }

      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: providers.length,
        itemBuilder: (context, index) {
          final provider = providers[index];
          final isSelected = controller.selectedProvider?.code == provider.code;

          Color badgeColor = provider.fees == 0
              ? Colors.green
              : Colors.transparent;

          Color textColor = provider.fees == 0 ? Colors.white : Colors.red;

          return Card(
            color: isSelected ? Colors.blue.shade50 : AppColors.white,
            child: ListTile(
              leading: provider.logoUrl.isNotEmpty
                  ? Image.network(provider.logoUrl, width: 40, height: 40)
                  : const Icon(Icons.account_balance_wallet),
              title: Text(
                provider.displayName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  provider.providerFeesLabel,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              onTap: () {
                controller.selectProvider(provider);
                if (onProviderSelected != null) {
                  onProviderSelected!();
                }
              },
            ),
          );
        },
      );
    }

    return const SizedBox.shrink();
  }
}
