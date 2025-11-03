import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/providers/providers_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_flow/transaction_flow_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_processing/transaction_processing_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/multi_transfer/multi_transfer_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transfer_recipient.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/multi_transfer_result.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/constants/transaction_limits.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/extensions/formatting_extensions.dart';
import 'package:welloo_sdk/src/shared/entities/transaction_flow_data.dart';

/// Base class for all transaction flows with common logic
abstract class BaseTransactionFlow extends StatefulWidget {
  final ProviderRepository providerRepo;
  final Wallet? wallet;

  const BaseTransactionFlow({
    super.key,
    required this.providerRepo,
    this.wallet,
  });

  /// The type of transaction (deposit, transfer, payment)
  TransactionType get transactionType;

  /// The title to display in the app bar
  String get title;

  /// Build the steps for this transaction flow
  List<Step> buildTransactionSteps(
    BuildContext context,
    BaseTransactionFlowState state,
  );

  /// Create the processing cubit for this transaction type
  TransactionProcessingCubit createProcessingCubit();

  /// Build the transaction request from flow data
  TransactionRequest buildRequest(TransactionFlowData data);

  @override
  State<BaseTransactionFlow> createState() => BaseTransactionFlowState();
}

class BaseTransactionFlowState extends State<BaseTransactionFlow> {
  late ProvidersCubit _providersCubit;
  late TransactionFlowCubit _flowCubit;
  late TransactionProcessingCubit _processingCubit;
  MultiTransferCubit? _multiTransferCubit;
  MultiTransferResult? _multiTransferResult;
  int _currentStep = 0;
  TransactionRequest? _lastRequest;

  @override
  void initState() {
    super.initState();

    _providersCubit = ProvidersCubit(
      providerRepo: widget.providerRepo,
      transactionType: widget.transactionType,
    );

    _flowCubit = TransactionFlowCubit(
      transactionType: widget.transactionType,
      senderWallet: widget.wallet,
    );

    _processingCubit = widget.createProcessingCubit();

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

  bool get isMultiTransfer =>
      widget.transactionType == TransactionType.transfer &&
      _flowCubit.selectedContacts.length > 1;

  ProvidersCubit get providersCubit => _providersCubit;
  TransactionFlowCubit get flowCubit => _flowCubit;
  TransactionProcessingCubit get processingCubit => _processingCubit;
  MultiTransferCubit? get multiTransferCubit => _multiTransferCubit;
  int get currentStep => _currentStep;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        handleBackNavigation(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: AppColors.mainVariant2,
          foregroundColor: AppColors.white,
          centerTitle: true,
          title: Text(
            widget.title,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => handleBackNavigation(context),
          ),
        ),
        body: BlocBuilder<TransactionFlowCubit, TransactionFlowState>(
          bloc: _flowCubit,
          builder: (context, state) {
            print(
              '🔄 BlocBuilder reconstruit - amount=${state.amount}, phoneNumber=${state.phoneNumber}, selectedContacts=${state.selectedContacts.length}',
            );
            return Stepper(
              connectorColor: WidgetStatePropertyAll(AppColors.second),
              type: StepperType.vertical,
              currentStep: _currentStep,
              onStepContinue: onStepContinue,
              onStepCancel: onStepCancel,
              controlsBuilder: (context, details) {
                if (_currentStep == 0 || _currentStep >= 3) {
                  return const SizedBox.shrink();
                }

                final canContinue = canContinueStepWithState(state);
                print(
                  '🔘 controlsBuilder appelé - step=$_currentStep, canContinue=$canContinue',
                );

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
              steps: widget.buildTransactionSteps(context, this),
            );
          },
        ),
      ),
    );
  }

  StepState getStepState(int step) {
    if (_currentStep > step) {
      return StepState.complete;
    } else if (_currentStep == step) {
      return StepState.editing;
    } else {
      return StepState.indexed;
    }
  }

  Future<void> onStepContinue() async {
    if (!validateCurrentStep()) {
      return;
    }

    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    } else if (_currentStep == 2) {
      setState(() {
        _currentStep = 3;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        processTransaction();
      });
    }
  }

  void onStepCancel() {
    if (_currentStep >= 3) {
      return;
    }

    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  void handleBackNavigation(BuildContext context) {
    if (_currentStep >= 3) {
      return;
    }

    if (_currentStep == 0) {
      Navigator.of(context).pop(TransactionResult.canceled());
      return;
    }

    setState(() {
      _currentStep--;
    });
  }

  bool canContinueStep() {
    return canContinueStepWithState(_flowCubit.state);
  }

  bool canContinueStepWithState(TransactionFlowState state) {
    switch (_currentStep) {
      case 0:
        return state.selectedProvider != null;

      case 1:
        if (state.phoneNumber == null || state.phoneNumber!.isEmpty) {
          return false;
        }

        final cleanPhone = state.phoneNumber!.replaceAll(RegExp(r'[^\d]'), '');
        if (cleanPhone.length != PHONE_NUMBER_LENGTH) {
          return false;
        }

        if (state.selectedProvider != null &&
            state.selectedProvider!.phoneNumberPrefixes.isNotEmpty) {
          if (!state.selectedProvider!.isValidPhoneNumber(cleanPhone)) {
            return false;
          }
        }

        if (widget.transactionType == TransactionType.transfer &&
            state.selectedContacts.isEmpty) {
          return false;
        }

        return true;

      case 2:
        final isMultiTransfer =
            widget.transactionType == TransactionType.transfer &&
            state.selectedContacts.length > 1;

        if (isMultiTransfer) {
          print(
            '🔍 DEBUG Multi-transfer validation: allContactsHaveAmounts=${_flowCubit.allContactsHaveAmounts()}, validateBalance=${_flowCubit.validateMultiTransferBalance()}',
          );
          if (!_flowCubit.allContactsHaveAmounts()) {
            return false;
          }

          return _flowCubit.validateMultiTransferBalance();
        }

        print(
          '🔍 DEBUG Single transfer validation: amount=${state.amount}, amount>0=${state.amount != null && state.amount! > 0}',
        );
        if (state.amount == null || state.amount! <= 0) {
          return false;
        }

        print(
          '🔍 DEBUG Single transfer validation: amount=${state.amount}, validateLimit=${_flowCubit.validateAmountLimit(state.amount!)}, validateBalance=${_flowCubit.validateBalance(state.amount!)}',
        );
        return _flowCubit.validateAmountLimit(state.amount!) &&
            _flowCubit.validateBalance(state.amount!);

      default:
        return true;
    }
  }

  bool validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_flowCubit.selectedProvider == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Veuillez sélectionner un opérateur')),
          );
          return false;
        }
        return true;

      case 1:
        if (_flowCubit.phoneNumber == null || _flowCubit.phoneNumber!.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Veuillez saisir un numéro de téléphone'),
            ),
          );
          return false;
        }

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
        if (isMultiTransfer) {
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

        if (_flowCubit.amount == null || _flowCubit.amount! <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Veuillez saisir un montant valide')),
          );
          return false;
        }

        if (!_flowCubit.validateAmountLimit(_flowCubit.amount!)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Le montant maximum est de 1 000 000 F CFA'),
            ),
          );
          return false;
        }

        if (!_flowCubit.validateBalance(_flowCubit.amount!)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_flowCubit.getInsufficientBalanceMessage())),
          );
          return false;
        }

        return true;

      default:
        return true;
    }
  }

  Future<void> processTransaction() async {
    if (isMultiTransfer) {
      await processMultiTransfer();
    } else {
      await processSingleTransfer();
    }
  }

  Future<void> processSingleTransfer() async {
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

  Future<void> processMultiTransfer() async {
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
        senderPhoneNumber: widget.wallet?.telephone ?? '',
        providerCode: _flowCubit.selectedProvider!.code,
      );

      setState(() {});

      await Future.delayed(const Duration(milliseconds: 100));

      await _multiTransferCubit!.processAllTransfers();

      // Récupérer le résultat depuis l'état émis
      final state = _multiTransferCubit!.state;
      if (state is MultiTransferCompleted) {
        _multiTransferResult = state.result;
      }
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

  void handleComplete() {
    if (!mounted) return;

    if (_processingCubit.state is ProcessingSuccess) {
      final successState = _processingCubit.state as ProcessingSuccess;
      Navigator.of(context).pop(successState.result);
    } else if (_multiTransferResult != null) {
      // Utilise le résultat stocké qui contient le vrai statut
      Navigator.of(context).pop(_multiTransferResult);
    } else if (_multiTransferCubit != null) {
      // Fallback si le résultat n'est pas stocké (ne devrait pas arriver)
      final result = _multiTransferCubit!.recipients;
      final hasAnyFailure = result.any(
        (r) => r.status == TransferStatus.failed,
      );
      final hasAllSucceeded = result.every(
        (r) => r.status == TransferStatus.success,
      );

      final status = hasAllSucceeded
          ? TransactionStatus.succeeded
          : (hasAnyFailure
                ? TransactionStatus.failed
                : TransactionStatus.succeeded);

      final multiResult = MultiTransferResult(
        recipients: result,
        status: status,
      );
      Navigator.of(context).pop(multiResult);
    }
  }

  void handleCancel() {
    if (!mounted) return;
    Navigator.of(context).pop(TransactionResult.canceled());
  }

  Future<void> handleRetrySingleTransaction() async {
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

  Future<void> handleRetryFailedTransfers() async {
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
      senderPhoneNumber: widget.wallet?.telephone ?? '',
      providerCode: _flowCubit.selectedProvider!.code,
    );

    setState(() {});

    await Future.delayed(const Duration(milliseconds: 100));

    await _multiTransferCubit!.processAllTransfers();

    // Récupérer le résultat depuis l'état émis
    final state = _multiTransferCubit!.state;
    if (state is MultiTransferCompleted) {
      _multiTransferResult = state.result;
    }
  }

  void moveToStep(int step) {
    setState(() {
      _currentStep = step;
    });
  }

  bool shouldShowAmountSubtitle() {
    if (_flowCubit.selectedContacts.length > 1) {
      return _flowCubit.selectedContacts.any((contact) {
        final amount = _flowCubit.getContactAmount(contact.phoneNumber);
        return amount != null && amount > 0;
      });
    }
    return _flowCubit.amount != null;
  }

  String? getAmountStepSubtitle() {
    if (_flowCubit.selectedContacts.length > 1) {
      int totalAmount = 0;
      int contactsWithAmount = 0;

      for (final contact in _flowCubit.selectedContacts) {
        final amount = _flowCubit.getContactAmount(contact.phoneNumber);
        if (amount != null && amount > 0) {
          totalAmount += amount;
          contactsWithAmount++;
        }
      }

      if (contactsWithAmount == 0) {
        return null;
      }

      final formattedAmount = totalAmount.formatAmount();
      final totalContacts = _flowCubit.selectedContacts.length;

      if (contactsWithAmount == totalContacts) {
        return '$formattedAmount au total';
      } else {
        return '$formattedAmount ($contactsWithAmount/$totalContacts contacts)';
      }
    } else if (_flowCubit.amount != null) {
      return _flowCubit.amount!.formatAmount();
    }
    return null;
  }
}
