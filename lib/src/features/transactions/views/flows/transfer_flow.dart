import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/transactions/views/flows/base_transaction_flow.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_processing/transaction_processing_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/transfer/transfer_amount_input_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/transfer/recipient_input_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/common/processing_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/common/provider_selector_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/transfer/multi_transfer_processing_step.dart';
import 'package:welloo_sdk/src/shared/entities/transaction_flow_data.dart';
import 'package:welloo_sdk/src/shared/extensions/formatting_extensions.dart';
import 'package:welloo_sdk/src/shared/widgets/currency_text.dart';

/// Transfer transaction flow
class TransferFlow extends BaseTransactionFlow {
  final String? senderPhoneNumber;

  const TransferFlow({
    super.key,
    required super.providerRepo,
    required super.wallet,
    this.senderPhoneNumber,
  });

  @override
  TransactionType get transactionType => TransactionType.transfer;

  @override
  String get title => transactionType.label;

  @override
  TransactionProcessingCubit createProcessingCubit() {
    return TransactionProcessingCubit(
      providerRepo: providerRepo,
    );
  }

  @override
  TransactionRequest buildRequest(TransactionFlowData data) {
    return TransferRequest(
      providerCode: data.providerCode,
      amount: data.amount,
      senderPhoneNumber: senderPhoneNumber ?? wallet?.telephone ?? '',
      recipientPhoneNumber: data.phoneNumber,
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

      // Step 1: Recipient Input
      Step(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Bénéficiaire(s)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (state.flowCubit.phoneNumber != null && state.currentStep >= 2)
              Text(
                _getPhoneStepSubtitle(state),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        content: RecipientInputStep(
          cubit: state.flowCubit,
          label: 'Numéro du bénéficiaire',
          hint: 'Entrez le numéro ou sélectionnez parmi vos contacts',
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
        content: TransferAmountInputStep(cubit: state.flowCubit),
        isActive: state.currentStep >= 2,
        state: state.getStepState(2),
      ),

      // Step 3: Processing
      Step(
        title: const Text(
          'Traitement',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: _buildProcessingStep(state),
        isActive: state.currentStep >= 3,
        state: state.getStepState(3),
      ),
    ];
  }

  String _getPhoneStepSubtitle(BaseTransactionFlowState state) {
    if (state.flowCubit.additionalData != null &&
        state.flowCubit.additionalData!.isNotEmpty) {
      final phoneNumbers = state.flowCubit.additionalData!.split(',');
      if (phoneNumbers.length > 1) {
        return '${phoneNumbers.length}';
      }
    }
    return state.flowCubit.phoneNumber!.formatPhoneNumber();
  }

  Widget _buildProcessingStep(BaseTransactionFlowState state) {
    if (state.isMultiTransfer && state.multiTransferCubit != null) {
      return MultiTransferProcessingStep(
        cubit: state.multiTransferCubit!,
        onRetryFailed: state.handleRetryFailedTransfers,
        onComplete: state.handleComplete,
        onCancel: state.handleCancel,
      );
    }
    return ProcessingStep(
      cubit: state.processingCubit,
      onRetry: state.handleRetrySingleTransaction,
      onComplete: state.handleComplete,
      onCancel: state.handleCancel,
    );
  }
}
