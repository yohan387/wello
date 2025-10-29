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
      return Center(child: Text((state).message));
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

          return Card(
            color: isSelected ? Colors.blue.shade50 : AppColors.white,
            child: ListTile(
              leading: provider.logoUrl.isNotEmpty
                  ? Image.network(provider.logoUrl, width: 40, height: 40)
                  : const Icon(Icons.account_balance_wallet),
              title: Text(
                provider.displayName,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Frais: ${provider.fees} %'),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: Colors.blue)
                  : null,
              onTap: () {
                controller.selectProvider(provider);
                // Automatically move to next step after selection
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
