import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/controllers/transaction_controller.dart';
import 'package:welloo_sdk/src/models/transaction_request.dart';
import 'package:welloo_sdk/src/models/transaction_result.dart';
import 'package:welloo_sdk/src/models/transaction_type.dart';
import 'package:welloo_sdk/src/services/provider_registry.dart';
import 'package:welloo_sdk/src/views/steps/amount_input_step.dart';
import 'package:welloo_sdk/src/views/steps/phone_input_step.dart';
import 'package:welloo_sdk/src/views/steps/processing_step.dart';
import 'package:welloo_sdk/src/views/steps/provider_selector_step.dart';
import 'package:welloo_sdk/src/views/steps/recipient_input_step.dart';

/// Generic transaction flow that works for all transaction types
class TransactionFlow extends StatefulWidget {
  final TransactionType transactionType;
  final TransactionRequest Function(TransactionFlowData) buildRequest;
  final ProviderRegistry registry;
  final String? accessToken;

  const TransactionFlow({
    super.key,
    required this.transactionType,
    required this.buildRequest,
    required this.registry,
    this.accessToken,
  });

  @override
  State<TransactionFlow> createState() => _TransactionFlowState();
}

class _TransactionFlowState extends State<TransactionFlow> {
  late TransactionController _controller;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _controller = TransactionController(
      registry: widget.registry,
      transactionType: widget.transactionType,
    );
    _controller.loadProviders(accessToken: widget.accessToken);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackNavigation(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.transactionType.label),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => _handleBackNavigation(context),
          ),
        ),
        body: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            // Show error if occurred
            if (_controller.state is TransactionError) {
              final error = _controller.state as TransactionError;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(error.message),
                    backgroundColor: Colors.red,
                  ),
                );
              });
            }

            return Stepper(
              type: StepperType.vertical,
              currentStep: _currentStep,
              onStepContinue: _onStepContinue,
              onStepCancel: _onStepCancel,
              controlsBuilder: (context, details) {
                // Don't show controls during processing step
                if (_currentStep >= 3) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(top: 16.0),
                  child: Row(
                    children: [
                      ElevatedButton(
                        onPressed: details.onStepContinue,
                        child: const Text('Continue'),
                      ),
                      const SizedBox(width: 8),
                      if (_currentStep > 0)
                        TextButton(
                          onPressed: details.onStepCancel,
                          child: const Text('Back'),
                        ),
                    ],
                  ),
                );
              },
              steps: [
                Step(
                  title: const Text('Select Provider'),
                  subtitle: _controller.selectedProvider != null
                      ? Text(_controller.selectedProvider!.displayName)
                      : null,
                  content: ProviderSelectorStep(controller: _controller),
                  isActive: _currentStep >= 0,
                  state: _getStepState(0),
                ),
                Step(
                  title: Text(_getPhoneStepTitle()),
                  subtitle: _controller.phoneNumber != null
                      ? Text(_getPhoneStepSubtitle())
                      : null,
                  content: _buildPhoneInputStep(),
                  isActive: _currentStep >= 1,
                  state: _getStepState(1),
                ),
                Step(
                  title: const Text('Amount'),
                  subtitle: _controller.amount != null
                      ? Text('${_controller.amount! / 100} FCFA')
                      : null,
                  content: AmountInputStep(controller: _controller),
                  isActive: _currentStep >= 2,
                  state: _getStepState(2),
                ),
                Step(
                  title: const Text('Processing'),
                  content: ProcessingStep(controller: _controller),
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
        return 'Phone Number';
      case TransactionType.payment:
        return 'Phone Number';
      case TransactionType.transfer:
        return 'Destinataire(s)';
    }
  }

  String _getPhoneStepSubtitle() {
    // For transfer with multiple recipients
    if (widget.transactionType == TransactionType.transfer &&
        _controller.additionalData != null &&
        _controller.additionalData!.isNotEmpty) {
      final phoneNumbers = _controller.additionalData!.split(',');
      if (phoneNumbers.length > 1) {
        return '${phoneNumbers.length} destinataires';
      }
    }
    return _controller.phoneNumber!;
  }

  Widget _buildPhoneInputStep() {
    // Use RecipientInputStep for transfer (with contact selection)
    if (widget.transactionType == TransactionType.transfer) {
      return RecipientInputStep(
        controller: _controller,
        label: 'Numéro du destinataire',
        hint: 'Entrez le numéro ou sélectionnez des contacts',
      );
    }

    // Use standard PhoneInputStep for other transaction types
    return PhoneInputStep(
      controller: _controller,
      label: _getPhoneLabel(),
      hint: _getPhoneHint(),
    );
  }

  String _getPhoneLabel() {
    switch (widget.transactionType) {
      case TransactionType.deposit:
        return 'Sender Phone Number';
      case TransactionType.payment:
        return 'Your Phone Number';
      case TransactionType.transfer:
        return 'Recipient Phone Number';
    }
  }

  String _getPhoneHint() {
    switch (widget.transactionType) {
      case TransactionType.deposit:
        return 'Enter the phone number sending money';
      case TransactionType.payment:
        return 'Enter your phone number';
      case TransactionType.transfer:
        return 'Enter recipient phone number';
    }
  }

  Future<void> _onStepContinue() async {
    if (!_validateCurrentStep()) {
      return;
    }

    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
    } else {
      // Build request and process
      await _processTransaction();
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0 && _currentStep < 3) {
      setState(() {
        _currentStep--;
      });
    }
  }

  /// Handle back navigation (system back button or AppBar back)
  void _handleBackNavigation(BuildContext context) {
    // If we're in the processing step (step 3), prevent going back
    if (_currentStep >= 4) {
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

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_controller.selectedProvider == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please select a provider')),
          );
          return false;
        }
        return true;

      case 1:
        if (_controller.phoneNumber == null ||
            _controller.phoneNumber!.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enter phone number')),
          );
          return false;
        }
        return true;

      case 2:
        if (_controller.amount == null || _controller.amount! <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enter a valid amount')),
          );
          return false;
        }
        return true;

      default:
        return true;
    }
  }

  Future<void> _processTransaction() async {
    try {
      // Build request from collected data
      final flowData = TransactionFlowData(
        providerCode: _controller.selectedProvider!.code,
        phoneNumber: _controller.phoneNumber!,
        amount: _controller.amount!,
        additionalData: _controller.additionalData,
      );

      final request = widget.buildRequest(flowData);

      // Process transaction
      final result = await _controller.process(request);

      // Return result to caller
      if (mounted) {
        Navigator.of(context).pop(result);
      }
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
}

/// Data collected during transaction flow
class TransactionFlowData {
  final String providerCode;
  final String phoneNumber;
  final int amount;
  final String? additionalData;

  const TransactionFlowData({
    required this.providerCode,
    required this.phoneNumber,
    required this.amount,
    this.additionalData,
  });
}
