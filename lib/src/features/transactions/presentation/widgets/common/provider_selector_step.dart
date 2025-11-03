import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/providers/providers_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_flow/transaction_flow_cubit.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

class ProviderSelectorStep extends StatelessWidget {
  final ProvidersCubit providersCubit;
  final TransactionFlowCubit flowCubit;
  final VoidCallback? onProviderSelected;

  const ProviderSelectorStep({
    super.key,
    required this.providersCubit,
    required this.flowCubit,
    this.onProviderSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProvidersCubit, ProvidersState>(
      bloc: providersCubit,
      builder: (context, state) {
        if (state is ProvidersLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ProvidersError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                IconButton(
                  icon: const Icon(Icons.refresh, size: 32),
                  color: AppColors.mainVariant2,
                  onPressed: () {
                    providersCubit.refreshProviders();
                  },
                  tooltip: 'Réessayer',
                ),
              ],
            ),
          );
        }

        if (state is ProvidersLoaded) {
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
              final isSelected = flowCubit.selectedProvider?.code == provider.code;

          Color badgeColor = provider.fees == 0
              ? Colors.green
              : Colors.transparent;

          Color textColor = provider.fees == 0 ? Colors.white : Colors.red;
          return Card(
            shadowColor: AppColors.lightBlue2,
            color: isSelected ? Colors.blue.shade50 : AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: ListTile(
              contentPadding: EdgeInsets.only(
                right: provider.fees == 0 ? 12 : 4,
                left: 8,
              ),
              leading: provider.logoUrl.isNotEmpty
                  ? Image.network(provider.logoUrl, width: 40, height: 40)
                  : const Icon(Icons.account_balance_wallet),
              title: Text(
                provider.displayName,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (provider.fees > 0)
                      const Text('Frais', style: TextStyle(color: Colors.grey)),
                    Text(
                      provider.providerFeesLabel,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              onTap: () {
                flowCubit.selectProvider(provider);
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
      },
    );
  }
}
