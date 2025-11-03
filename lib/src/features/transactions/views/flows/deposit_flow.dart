import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:welloo_sdk/src/features/transactions/views/flows/base_transaction_flow.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/deposit/deposit_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_processing/transaction_processing_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/deposit/deposit_amount_input_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/common/phone_input_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/common/processing_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/common/provider_selector_step.dart';
import 'package:welloo_sdk/src/shared/entities/transaction_flow_data.dart';
import 'package:welloo_sdk/src/shared/extensions/formatting_extensions.dart';
import 'package:welloo_sdk/src/shared/widgets/currency_text.dart';

/// Deposit transaction flow
class DepositFlow extends BaseTransactionFlow {
  const DepositFlow({
    super.key,
    required super.providerRepo,
    required super.wallet,
  });

  @override
  TransactionType get transactionType => TransactionType.deposit;

  @override
  String get title => transactionType.label;

  @override
  TransactionProcessingCubit createProcessingCubit() {
    return GetIt.instance<DepositCubit>();
  }

  @override
  TransactionRequest buildRequest(TransactionFlowData data) {
    return DepositRequest(
      providerCode: data.providerCode,
      amount: data.amount,
      senderPhoneNumber: data.phoneNumber,
      receiverPhoneNumber: wallet!.telephone,
    );
  }

  @override
  List<Step> buildTransactionSteps(BuildContext context, BaseTransactionFlowState state) {
    return [
      // Step 0: Provider Selection
      Step(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Opérateur',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (state.flowCubit.selectedProvider != null &&
                state.currentStep >= 1)
              Row(
                spacing: 4,
                children: [
                  Image.network(
                    state.flowCubit.selectedProvider!.logoUrl,
                    height: 24,
                    width: 24,
                  ),
                  Text(
                    state.flowCubit.selectedProvider!.displayName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
          ],
        ),
        content: ProviderSelectorStep(
          providersCubit: state.providersCubit,
          flowCubit: state.flowCubit,
          onProviderSelected: () {
            state.moveToStep(1);
          },
        ),
        isActive: state.currentStep >= 0,
        state: state.getStepState(0),
      ),

      // Step 1: Phone Input
      Step(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Numéro de dépôt',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (state.flowCubit.phoneNumber != null && state.currentStep >= 2)
              Text(
                state.flowCubit.phoneNumber!.formatPhoneNumber(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        content: PhoneInputStep(
          cubit: state.flowCubit,
          label: 'Numéro de dépôt',
          hint: 'Entrez le numéro de téléphone de l\'expéditeur',
        ),
        isActive: state.currentStep >= 1,
        state: state.getStepState(1),
      ),

      // Step 2: Amount Input
      Step(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Montant',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (state.shouldShowAmountSubtitle() && state.currentStep >= 2)
              FormattedAmountText(
                fontSize: 16,
                formattedAmount: state.getAmountStepSubtitle() ?? "",
              ),
          ],
        ),
        content: DepositAmountInputStep(cubit: state.flowCubit),
        isActive: state.currentStep >= 2,
        state: state.getStepState(2),
      ),

      // Step 3: Processing
      Step(
        title: const Text(
          'Traitement',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: ProcessingStep(
          cubit: state.processingCubit,
          onRetry: state.handleRetrySingleTransaction,
          onComplete: state.handleComplete,
          onCancel: state.handleCancel,
        ),
        isActive: state.currentStep >= 3,
        state: state.getStepState(3),
      ),
    ];
  }
}
