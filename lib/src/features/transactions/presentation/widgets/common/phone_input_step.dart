import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_flow/transaction_flow_cubit.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/widgets/phone_input.dart';

class PhoneInputStep extends StatelessWidget {
  final TransactionFlowCubit cubit;
  final String label;
  final String hint;

  const PhoneInputStep({
    super.key,
    required this.cubit,
    required this.label,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransactionFlowCubit, TransactionFlowState>(
      bloc: cubit,
      builder: (context, state) {
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.lightBlue,
            borderRadius: BorderRadius.circular(20),
          ),
          child: PhoneInput(
            label: label,
            hint: hint,
            helperText: hint,
            initialValue: state.phoneNumber,
            onChanged: (value) => cubit.setPhoneNumber(value),
          ),
        );
      },
    );
  }
}
