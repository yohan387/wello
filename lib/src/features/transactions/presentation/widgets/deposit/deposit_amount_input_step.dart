import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_flow/transaction_flow_cubit.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/widgets/amount_input.dart';

/// Simple amount input step for deposits and payments (single recipient)
class DepositAmountInputStep extends StatelessWidget {
  final TransactionFlowCubit cubit;

  const DepositAmountInputStep({super.key, required this.cubit});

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
          child: AmountInput(
            label: 'Montant',
            helperText: 'Saisissez le montant en FCFA',
            initialAmount: state.amount,
            onChanged: (amountInCents) => cubit.setAmount(amountInCents),
          ),
        );
      },
    );
  }
}
