import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:welloo_sdk/src/common/interfaces/provider_meta_data.dart';
import 'package:welloo_sdk/src/features/deposit/ui/states/get_deposit_providers_cubit.dart';

class DepositProviderSelectorPage extends StatefulWidget {
  final Function(ProviderMetaData) setProvider;
  const DepositProviderSelectorPage({super.key, required this.setProvider});

  @override
  State<DepositProviderSelectorPage> createState() =>
      _DepositProviderSelectorPageState();
}

class _DepositProviderSelectorPageState
    extends State<DepositProviderSelectorPage> {
  @override
  void initState() {
    super.initState();
    context.read<GetDepositProvidersCubit>().call();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GetDepositProvidersCubit, GetDepositProvidersState>(
      listener: (context, state) {},
      builder: (context, state) {
        if (state is GetDepositProvidersLoading) {}
        if (state is GetDepositProvidersFailure) {}
        if (state is GetDepositProvidersSuccess) {}
        return const SizedBox.shrink();
      },
    );
  }
}
