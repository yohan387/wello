import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/providers/providers_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_flow/transaction_flow_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_processing/transaction_processing_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/deposit/deposit_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/multi_transfer_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transfer_recipient.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/multi_transfer_result.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/extensions/formatting_extensions.dart';
import 'package:welloo_sdk/src/shared/constants/transaction_limits.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/deposit/deposit_amount_input_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/common/phone_input_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/common/processing_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/common/provider_selector_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/transfer/recipient_input_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/transfer/transfer_amount_input_step.dart';
import 'package:welloo_sdk/src/features/transactions/views/steps/transfer/multi_transfer_processing_step.dart';
import 'package:welloo_sdk/src/shared/entities/transaction_flow_data.dart';
import 'package:welloo_sdk/src/shared/widgets/currency_text.dart';

/// Generic transaction flow that works for all transaction types
class TransactionFlow extends StatefulWidget {
  final TransactionType transactionType;
  final TransactionRequest Function(TransactionFlowData) buildRequest;
  final ProviderRepository providerRepo;
  final String? senderPhoneNumber;
  final Wallet? senderWallet;

  const TransactionFlow({
    super.key,
    required this.transactionType,
    required this.buildRequest,
    required this.providerRepo,
    this.senderPhoneNumber,
    this.senderWallet,
  });

  @override
  State<TransactionFlow> createState() => _TransactionFlowState();
}

class _TransactionFlowState extends State<TransactionFlow> {
  late ProvidersCubit _providersCubit;
  late TransactionFlowCubit _flowCubit;
  late TransactionProcessingCubit _processingCubit;
  MultiTransferCubit? _multiTransferCubit;
  int _currentStep = 0;
  TransactionRequest? _lastRequest;

  @override
  void initState() {
    super.initState();

    final sl = GetIt.instance;

    _providersCubit = ProvidersCubit(
      providerRepo: widget.providerRepo,
      transactionType: widget.transactionType,
    );

    _flowCubit = TransactionFlowCubit(
      transactionType: widget.transactionType,
      senderWallet: widget.senderWallet,
    );

    if (widget.transactionType == TransactionType.deposit) {
      _processingCubit = sl<DepositCubit>();
      log('TransactionFlow: Created DepositCubit for deposit transaction');
    } else {
      _processingCubit = TransactionProcessingCubit(
        providerRepo: widget.providerRepo,
      );
      log('TransactionFlow: Created TransactionProcessingCubit for ${widget.transactionType}');
    }

    _providersCubit.loadProviders();
  }

  @override
  void dispose() {
    _providersCubit.close();
    _flowCubit.close();
    _processingCubit.close();
    _multiTransferCubit?.close();
    super.dispose();
  }

  bool get _isMultiTransfer =>
      widget.transactionType == TransactionType.transfer &&
      _flowCubit.selectedContacts.length > 1;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackNavigation(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: AppColors.mainVariant2,
          foregroundColor: AppColors.white,
          centerTitle: true,
          title: Text(
            widget.transactionType.label,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => _handleBackNavigation(context),
          ),
        ),
        body: BlocBuilder<TransactionFlowCubit, TransactionFlowState>(
          bloc: _flowCubit,
          builder: (context, state) {

            return Stepper(
              connectorColor: WidgetStatePropertyAll(AppColors.second),
              type: StepperType.vertical,
              currentStep: _currentStep,
              onStepContinue: _onStepContinue,
              onStepCancel: _onStepCancel,
              controlsBuilder: (context, details) {
                // Don't show controls for provider selection (auto-advance) and processing step
                if (_currentStep == 0 || _currentStep >= 3) {
                  return const SizedBox.shrink();
                }

                final canContinue = _canContinueStep();

                return Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (_currentStep > 0)
                        TextButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: AppColors.grey,
                          ),
                          onPressed: details.onStepCancel,
                          child: const Text('Retour'),
                        ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: canContinue
                              ? AppColors.mainVariant2
                              : AppColors.grey,
                          foregroundColor: AppColors.white,
                        ),
                        onPressed: canContinue ? details.onStepContinue : null,
                        child: const Text('Continuer'),
                      ),
                    ],
                  ),
                );
              },
              steps: [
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
                      if (_flowCubit.selectedProvider != null &&
                          _currentStep >= 1)
                        Row(
                          spacing: 4,
                          children: [
                            Image.network(
                              _flowCubit.selectedProvider!.logoUrl,
                              height: 24,
                              width: 24,
                            ),

                            Text(
                              _flowCubit.selectedProvider!.displayName,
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
                    providersCubit: _providersCubit,
                    flowCubit: _flowCubit,
                    onProviderSelected: () {
                      // Automatically advance to next step
                      setState(() {
                        _currentStep = 1;
                      });
                    },
                  ),
                  isActive: _currentStep >= 0,
                  state: _getStepState(0),
                ),
                Step(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _getPhoneStepTitle(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_flowCubit.phoneNumber != null && _currentStep >= 2)
                        Text(
                          _getPhoneStepSubtitle(),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),

                  content: _buildPhoneInputStep(),
                  isActive: _currentStep >= 1,
                  state: _getStepState(1),
                ),
                Step(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Montant',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_shouldShowAmountSubtitle() && _currentStep >= 2)
                        FormattedAmountText(
                          fontSize: 16,
                          formattedAmount: _getAmountStepSubtitle() ?? "",
                        ),
                    ],
                  ),

                  content: _buildAmountInputStep(),
                  isActive: _currentStep >= 2,
                  state: _getStepState(2),
                ),
                Step(
                  title: const Text(
                    'Traitement',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  content: _buildProcessingStep(),
                  isActive: _currentStep >= 3,
                  state: _getStepState(3),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  StepState _getStepState(int step) {
    if (_currentStep > step) {
      return StepState.complete;
    } else if (_currentStep == step) {
      return StepState.editing;
    } else {
      return StepState.indexed;
    }
  }

  String _getPhoneStepTitle() {
    switch (widget.transactionType) {
      case TransactionType.deposit:
        return 'Numéro de dépôt';
      case TransactionType.payment:
        return 'Phone Number';
      case TransactionType.transfer:
        return 'Bénéficiaire(s)';
    }
  }

  String _getPhoneStepSubtitle() {
    // For transfer with multiple recipients
    if (widget.transactionType == TransactionType.transfer &&
        _flowCubit.additionalData != null &&
        _flowCubit.additionalData!.isNotEmpty) {
      final phoneNumbers = _flowCubit.additionalData!.split(',');
      if (phoneNumbers.length > 1) {
        return '${phoneNumbers.length}';
      }
    }
    return _flowCubit.phoneNumber!.formatPhoneNumber();
  }

  Widget _buildPhoneInputStep() {
    // Use RecipientInputStep for transfer (with contact selection)
    if (widget.transactionType == TransactionType.transfer) {
      return RecipientInputStep(
        cubit: _flowCubit,
        label: _getPhoneLabel(),
        hint: _getPhoneHint(),
      );
    }

    // Use standard PhoneInputStep for other transaction types
    return PhoneInputStep(
      cubit: _flowCubit,
      label: _getPhoneLabel(),
      hint: _getPhoneHint(),
    );
  }

  Widget _buildAmountInputStep() {
    // Use TransferAmountInputStep for transfers (supports multiple recipients)
    if (widget.transactionType == TransactionType.transfer) {
      return TransferAmountInputStep(cubit: _flowCubit);
    }

    // Use DepositAmountInputStep for deposits and payments (single amount)
    return DepositAmountInputStep(cubit: _flowCubit);
  }

  Widget _buildProcessingStep() {
    if (_isMultiTransfer && _multiTransferCubit != null) {
      return MultiTransferProcessingStep(
        cubit: _multiTransferCubit!,
        onRetryFailed: _handleRetryFailedTransfers,
        onComplete: _handleComplete,
        onCancel: _handleCancel,
      );
    }
    return ProcessingStep(
      cubit: _processingCubit,
      onRetry: _handleRetrySingleTransaction,
      onComplete: _handleComplete,
      onCancel: _handleCancel,
    );
  }

  bool _shouldShowAmountSubtitle() {
    // For multi-transfer, check if at least one contact has an amount
    if (_flowCubit.selectedContacts.length > 1) {
      return _flowCubit.selectedContacts.any((contact) {
        final amount = _flowCubit.getContactAmount(contact.phoneNumber);
        return amount != null && amount > 0;
      });
    }
    // For single transfer, check if amount is set
    return _flowCubit.amount != null;
  }

  String? _getAmountStepSubtitle() {
    if (_flowCubit.selectedContacts.length > 1) {
      // Multiple recipients - show total of entered amounts with progress
      int totalAmount = 0;
      int contactsWithAmount = 0;

      for (final contact in _flowCubit.selectedContacts) {
        final amount = _flowCubit.getContactAmount(contact.phoneNumber);
        if (amount != null && amount > 0) {
          totalAmount += amount;
          contactsWithAmount++;
        }
      }

      // Show nothing if no amounts entered yet
      if (contactsWithAmount == 0) {
        return null;
      }

      // Show total with progress indicator
      final formattedAmount = totalAmount.formatAmount();
      final totalContacts = _flowCubit.selectedContacts.length;

      if (contactsWithAmount == totalContacts) {
        // All amounts entered
        return '$formattedAmount au total';
      } else {
        // Partial amounts entered
        return '$formattedAmount ($contactsWithAmount/$totalContacts contacts)';
      }
    } else if (_flowCubit.amount != null) {
      return _flowCubit.amount!.formatAmount();
    }
    return null;
  }

  String _getPhoneLabel() {
    switch (widget.transactionType) {
      case TransactionType.deposit:
        return 'Numéro de dépôt';
      case TransactionType.payment:
        return 'Votre numéro de téléphone';
      case TransactionType.transfer:
        return 'Numéro du bénéficiaire';
    }
  }

  String _getPhoneHint() {
    switch (widget.transactionType) {
      case TransactionType.deposit:
        return 'Entrez le numéro de téléphone de l\'expéditeur';
      case TransactionType.payment:
        return 'Entez le numéro de téléphone';
      case TransactionType.transfer:
        return 'Entrez le numéro ou sélectionnez parmi vos contacts';
    }
  }

  Future<void> _onStepContinue() async {
    if (!_validateCurrentStep()) {
      return;
    }

    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    } else if (_currentStep == 2) {
      // Move to processing step
      setState(() {
        _currentStep = 3;
      });

      // Start processing automatically after the UI updates
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _processTransaction();
      });
    }
  }

  void _onStepCancel() {
    // Prevent going back once at processing step
    if (_currentStep >= 3) {
      return;
    }

    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  /// Handle back navigation (system back button or AppBar back)
  void _handleBackNavigation(BuildContext context) {
    // Prevent going back once at processing step
    if (_currentStep >= 3) {
      return;
    }

    // If we're at the first step, close the page and return canceled result
    if (_currentStep == 0) {
      Navigator.of(context).pop(TransactionResult.canceled());
      return;
    }

    // Otherwise, go to previous step
    setState(() {
      _currentStep--;
    });
  }

  /// Check if user can continue to next step (used to enable/disable continue button)
  bool _canContinueStep() {
    switch (_currentStep) {
      case 0:
        // Provider must be selected
        return _flowCubit.selectedProvider != null;

      case 1:
        // Phone number validation
        if (_flowCubit.phoneNumber == null ||
            _flowCubit.phoneNumber!.isEmpty) {
          return false;
        }

        // Check phone number length
        final cleanPhone = _flowCubit.phoneNumber!.replaceAll(
          RegExp(r'[^\d]'),
          '',
        );
        if (cleanPhone.length != PHONE_NUMBER_LENGTH) {
          return false;
        }

        // Check provider prefixes
        if (_flowCubit.selectedProvider != null &&
            _flowCubit.selectedProvider!.phoneNumberPrefixes.isNotEmpty) {
          if (!_flowCubit.selectedProvider!.isValidPhoneNumber(cleanPhone)) {
            return false;
          }
        }

        // For multi-transfer, at least one recipient
        if (widget.transactionType == TransactionType.transfer &&
            _flowCubit.selectedContacts.isEmpty) {
          return false;
        }

        return true;

      case 2:
        // Amount validation
        if (_isMultiTransfer) {
          // All contacts must have amounts
          if (!_flowCubit.allContactsHaveAmounts()) {
            return false;
          }

          // Check balance
          return _flowCubit.validateMultiTransferBalance();
        }

        // Single amount validation
        if (_flowCubit.amount == null || _flowCubit.amount! <= 0) {
          return false;
        }

        // Check limit and balance
        return _flowCubit.validateAmountLimit(_flowCubit.amount!) &&
            _flowCubit.validateBalance(_flowCubit.amount!);

      default:
        return true;
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        // Provider selection
        if (_flowCubit.selectedProvider == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Veuillez sélectionner un opérateur')),
          );
          return false;
        }
        return true;

      case 1:
        // Phone number / Recipients validation
        if (_flowCubit.phoneNumber == null ||
            _flowCubit.phoneNumber!.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Veuillez saisir un numéro de téléphone'),
            ),
          );
          return false;
        }

        // Check phone number length (10 digits)
        final cleanPhone = _flowCubit.phoneNumber!.replaceAll(
          RegExp(r'[^\d]'),
          '',
        );
        if (cleanPhone.length != PHONE_NUMBER_LENGTH) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Le numéro doit contenir 10 chiffres'),
            ),
          );
          return false;
        }

        // Check if phone number matches provider prefixes
        if (_flowCubit.selectedProvider != null &&
            _flowCubit.selectedProvider!.phoneNumberPrefixes.isNotEmpty) {
          final isValid = _flowCubit.selectedProvider!.isValidPhoneNumber(
            cleanPhone,
          );
          if (!isValid) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Ce numéro n\'est pas compatible avec ${_flowCubit.selectedProvider!.displayName}',
                ),
              ),
            );
            return false;
          }
        }

        // For multi-transfer, check if at least one recipient
        if (widget.transactionType == TransactionType.transfer &&
            _flowCubit.selectedContacts.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Veuillez sélectionner au moins un bénéficiaire'),
            ),
          );
          return false;
        }

        return true;

      case 2:
        // Amount validation
        // Multi-transfer validation
        if (_isMultiTransfer) {
          if (!_flowCubit.allContactsHaveAmounts()) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Veuillez saisir le montant pour tous les bénéficiaires',
                ),
              ),
            );
            return false;
          }

          // Check total amount against balance
          if (!_flowCubit.validateMultiTransferBalance()) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(_flowCubit.getInsufficientBalanceMessage()),
              ),
            );
            return false;
          }

          return true;
        }

        // Single transfer/deposit/payment validation
        if (_flowCubit.amount == null || _flowCubit.amount! <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Veuillez saisir un montant valide')),
          );
          return false;
        }

        // Check amount limit
        if (!_flowCubit.validateAmountLimit(_flowCubit.amount!)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Le montant maximum est de 1 000 000 F CFA'),
            ),
          );
          return false;
        }

        // Check balance for transfers
        if (!_flowCubit.validateBalance(_flowCubit.amount!)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_flowCubit.getInsufficientBalanceMessage()),
            ),
          );
          return false;
        }

        return true;

      default:
        return true;
    }
  }

  // ========== Transaction Processing ==========

  Future<void> _processTransaction() async {
    if (_isMultiTransfer) {
      await _processMultiTransfer();
    } else {
      await _processSingleTransfer();
    }
  }

  Future<void> _processSingleTransfer() async {
    try {
      final flowData = TransactionFlowData(
        providerCode: _flowCubit.selectedProvider!.code,
        phoneNumber: _flowCubit.phoneNumber!,
        amount: _flowCubit.amount!,
        additionalData: _flowCubit.additionalData,
      );

      final request = widget.buildRequest(flowData);
      _lastRequest = request;

      await _processingCubit.process(request);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Transaction failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _processMultiTransfer() async {
    try {
      final recipients = _flowCubit.selectedContacts.map((contact) {
        final amount = _flowCubit.getContactAmount(contact.phoneNumber) ?? 0;
        return TransferRecipient(
          phoneNumber: contact.phoneNumber,
          displayName: contact.displayName,
          amount: amount,
        );
      }).toList();

      final providerService = widget.providerRepo.findProviderFor(
        TransferRequest(
          providerCode: _flowCubit.selectedProvider!.code,
          amount: 0,
          senderPhoneNumber: '',
          recipientPhoneNumber: '',
        ),
      );

      if (providerService == null) {
        throw Exception('No provider service found');
      }

      _multiTransferCubit = MultiTransferCubit(
        recipients: recipients,
        providerService: providerService,
        senderPhoneNumber: widget.senderPhoneNumber ?? '',
        providerCode: _flowCubit.selectedProvider!.code,
      );

      setState(() {});

      // Wait for UI to rebuild before starting transfers
      await Future.delayed(const Duration(milliseconds: 100));

      await _multiTransferCubit!.processAllTransfers();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Multi-transfer failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ========== Action Handlers ==========

  void _handleComplete() {
    if (!mounted) return;

    // Check if we have a ProcessingSuccess state
    if (_processingCubit.state is ProcessingSuccess) {
      final successState = _processingCubit.state as ProcessingSuccess;
      Navigator.of(context).pop(successState.result);
    } else if (_multiTransferCubit != null) {
      final result = _multiTransferCubit!.recipients;
      final multiResult = MultiTransferResult(
        recipients: result,
        status: TransactionStatus.succeeded,
      );
      Navigator.of(context).pop(multiResult);
    }
  }

  void _handleCancel() {
    if (!mounted) return;
    Navigator.of(context).pop(TransactionResult.canceled());
  }

  Future<void> _handleRetrySingleTransaction() async {
    if (_lastRequest == null) return;

    TransactionRequest newRequest;

    if (_lastRequest is DepositRequest) {
      newRequest = (_lastRequest as DepositRequest).copyWithNewIdempotencyKey();
    } else if (_lastRequest is PaymentRequest) {
      newRequest = (_lastRequest as PaymentRequest).copyWithNewIdempotencyKey();
    } else if (_lastRequest is TransferRequest) {
      newRequest = (_lastRequest as TransferRequest)
          .copyWithNewIdempotencyKey();
    } else {
      return;
    }

    _lastRequest = newRequest;
    await _processingCubit.process(newRequest);
  }

  Future<void> _handleRetryFailedTransfers() async {
    if (_multiTransferCubit == null) return;

    final allRecipients = _multiTransferCubit!.recipients;

    final updatedRecipients = allRecipients.map((r) {
      if (r.status == TransferStatus.failed) {
        return r.copyWith(status: TransferStatus.pending, errorMessage: null);
      }
      return r;
    }).toList();

    final providerService = widget.providerRepo.findProviderFor(
      TransferRequest(
        providerCode: _flowCubit.selectedProvider!.code,
        amount: 0,
        senderPhoneNumber: '',
        recipientPhoneNumber: '',
      ),
    );

    if (providerService == null) {
      throw Exception('No provider service found');
    }

    _multiTransferCubit = MultiTransferCubit(
      recipients: updatedRecipients,
      providerService: providerService,
      senderPhoneNumber: widget.senderPhoneNumber ?? '',
      providerCode: _flowCubit.selectedProvider!.code,
    );

    setState(() {});

    // Wait for UI to rebuild before starting transfers
    await Future.delayed(const Duration(milliseconds: 100));

    await _multiTransferCubit!.processAllTransfers();
  }
}
