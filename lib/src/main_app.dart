import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:welloo_sdk/src/common/others/dependencies_injections.dart';

import 'package:welloo_sdk/src/common/states/current_page_step_cubit.dart';
import 'package:welloo_sdk/src/features/deposit/ui/states/get_deposit_providers_cubit.dart';

class MainSdkWrapper extends StatelessWidget {
  final Widget child;

  const MainSdkWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => TransactionStepCubit()),
        BlocProvider(create: (context) => sl<GetDepositProvidersCubit>()),
      ],
      child: child,
    );
  }
}
