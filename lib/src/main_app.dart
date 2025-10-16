import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:welloo_sdk/src/common/states/current_page_step_cubit.dart';

class MainSdkWrapper extends StatelessWidget {
  final Widget child;

  const MainSdkWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [BlocProvider(create: (context) => TransactionStepCubit())],
      child: child,
    );
  }
}
