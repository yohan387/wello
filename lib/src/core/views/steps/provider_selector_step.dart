import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/core/controllers/transaction_controller.dart';

class ProviderSelectorStep extends StatelessWidget {
  final TransactionController controller;

  const ProviderSelectorStep({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final state = controller.state;

    if (state is TransactionLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (state is TransactionError) {
      return Center(
        child: Text(
          (state).message,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (state is TransactionProvidersLoaded) {
      final providers = state.providers;

      if (providers.isEmpty) {
        return const Center(
          child: Text('No providers available'),
        );
      }

      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: providers.length,
        itemBuilder: (context, index) {
          final provider = providers[index];
          final isSelected =
              controller.selectedProvider?.code == provider.code;

          return Card(
            color: isSelected ? Colors.blue.shade50 : null,
            child: ListTile(
              leading: provider.logoUrl.isNotEmpty
                  ? Image.network(provider.logoUrl, width: 40, height: 40)
                  : const Icon(Icons.account_balance_wallet),
              title: Text(provider.displayName),
              subtitle: Text('Fees: ${provider.fees} FCFA'),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: Colors.blue)
                  : null,
              onTap: () => controller.selectProvider(provider),
            ),
          );
        },
      );
    }

    return const SizedBox.shrink();
  }
}
