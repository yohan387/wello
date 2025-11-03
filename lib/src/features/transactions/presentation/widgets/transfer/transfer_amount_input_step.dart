import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_flow/transaction_flow_cubit.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/shared/widgets/amount_input.dart';
import 'package:welloo_sdk/src/shared/widgets/balance_display_row.dart';
import 'package:welloo_sdk/src/features/wallet/domain/usecases/get_wallet_balance_usecase.dart';
import 'package:welloo_sdk/src/shared/di/dependencies.dart';

/// Amount input step for transfers (supports multiple recipients with individual amounts)
class TransferAmountInputStep extends StatefulWidget {
  final TransactionFlowCubit cubit;

  const TransferAmountInputStep({super.key, required this.cubit});

  @override
  State<TransferAmountInputStep> createState() =>
      _TransferAmountInputStepState();
}

class _TransferAmountInputStepState extends State<TransferAmountInputStep> {
  bool _sameAmountForAll = true;
  bool _isLoadingBalance = true;
  String? _balanceError;

  final List<FocusNode> _focusNodes = [];

  @override
  void initState() {
    super.initState();
    _initializeFocusNodes();
    _refreshBalance();
  }

  Future<void> _refreshBalance() async {
    setState(() {
      _isLoadingBalance = true;
      _balanceError = null;
    });

    try {
      final getWalletBalanceUseCase = sl<GetWalletBalanceUseCase>();
      final result = await getWalletBalanceUseCase(forceRefresh: true);

      result.fold(
        (failure) {
          setState(() {
            _balanceError = failure.userMessage;
            _isLoadingBalance = false;
          });
        },
        (wallet) {
          widget.cubit.updateWallet(wallet);
          setState(() {
            _isLoadingBalance = false;
          });
        },
      );
    } catch (e) {
      setState(() {
        _balanceError = 'Erreur lors de la récupération du solde';
        _isLoadingBalance = false;
      });
    }
  }

  @override
  void dispose() {
    _disposeFocusNodes();
    super.dispose();
  }

  void _initializeFocusNodes() {
    _disposeFocusNodes(); // Clean up existing nodes
    _focusNodes.clear();
    for (int i = 0; i < widget.cubit.state.selectedContacts.length; i++) {
      _focusNodes.add(FocusNode());
    }
  }

  void _disposeFocusNodes() {
    for (final node in _focusNodes) {
      node.dispose();
    }
  }

  void _ensureFocusNodesCount() {
    final contactsCount = widget.cubit.state.selectedContacts.length;
    if (_focusNodes.length != contactsCount) {
      _initializeFocusNodes();
    }
  }

  String? _getBalanceErrorMessage() {
    // Vérifier le solde seulement pour les transferts
    if (!widget.cubit.validateMultiTransferBalance() &&
        widget.cubit.allContactsHaveAmounts()) {
      return widget.cubit.getInsufficientBalanceMessage();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransactionFlowCubit, TransactionFlowState>(
      bloc: widget.cubit,
      builder: (context, state) {
        final hasMultipleContacts = state.selectedContacts.length > 1;
        final balanceError = _getBalanceErrorMessage();

        if (!_sameAmountForAll) {
          _ensureFocusNodesCount();
        }

        return Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.lightBlue,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Widget d'affichage du solde
              if (_isLoadingBalance)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.second,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Chargement du solde...',
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              else if (_balanceError != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade700,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: AppColors.white, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _balanceError!,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else if (widget.cubit.senderWallet != null)
                BalanceDisplayRow(
                  label: 'Solde disponible',
                  value:
                      '${widget.cubit.senderWallet!.solde.toStringAsFixed(0)} F CFA',
                ),
              const SizedBox(height: 16),

              if (!hasMultipleContacts) ...[
                AmountInput(
                  label: 'Montant',
                  helperText: 'Saisissez le montant à envoyer en FCFA',
                  initialAmount: widget.cubit.amount,
                  onChanged: (amount) => widget.cubit.setAmount(amount),
                ),
                if (balanceError != null) ...[
                  const SizedBox(height: 12),
                  buildWaringMessage(balanceError),
                ],
              ],

              if (hasMultipleContacts) ...[
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.second.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildModeOption(
                              title: 'Même\nmontant',
                              subtitle: 'Pour tous',

                              isSelected: _sameAmountForAll,
                              onTap: () {
                                setState(() {
                                  _sameAmountForAll = true;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildModeOption(
                              title: 'Montants\nindividuels',
                              subtitle: 'Par bénéficiaire',

                              isSelected: !_sameAmountForAll,
                              onTap: () {
                                setState(() {
                                  _sameAmountForAll = false;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                if (_sameAmountForAll) ...[
                  if (balanceError != null) ...[
                    const SizedBox(height: 20),
                    buildWaringMessage(balanceError),
                  ],
                  if (balanceError == null) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Montant à envoyer à chaque bénéficiaire',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  AmountInput(
                    label: 'Montant',
                    initialAmount: widget.cubit.amount,
                    onChanged: (amount) {
                      for (final contact in widget.cubit.selectedContacts) {
                        widget.cubit.setContactAmount(
                          contact.phoneNumber,
                          amount,
                        );
                      }
                      setState(() {}); // Refresh to update summary
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ce montant sera envoyé à chacun des ${widget.cubit.selectedContacts.length} bénéficiaires',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                  _buildContactsListPreview(),
                ],

                if (!_sameAmountForAll) ...[
                  Text(
                    'Saisissez le montant pour chaque bénéficiaire',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: widget.cubit.selectedContacts.length,
                    itemBuilder: (context, index) {
                      final contact = widget.cubit.selectedContacts[index];
                      return _buildContactAmountCard(contact, index);
                    },
                  ),
                  if (balanceError != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.orange.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              balanceError,
                              style: TextStyle(
                                color: Colors.orange.shade900,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  Container buildWaringMessage(String balanceError) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade300),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.orange.shade700,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              balanceError,
              style: TextStyle(
                color: Colors.orange.shade900,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeOption({
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.second : AppColors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.second : AppColors.transparent,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.second.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.grey[800],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: isSelected
                    ? Colors.white.withOpacity(0.9)
                    : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactsListPreview() {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            children: [
              Icon(Icons.people, color: AppColors.second, size: 20),
              const SizedBox(width: 8),
              Text(
                'Bénéficiaires (${widget.cubit.selectedContacts.length})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          Wrap(
            spacing: 4,
            runSpacing: 0,
            children: widget.cubit.selectedContacts.map((contact) {
              return Chip(
                backgroundColor: AppColors.second.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                side: BorderSide(
                  color: AppColors.second.withValues(alpha: 0.3),
                ),
                padding: EdgeInsets.all(0),
                label: Text(
                  contact.displayName,
                  style: const TextStyle(fontSize: 12),
                ),
                deleteIcon: const Icon(Icons.close, size: 14),
                onDeleted: () {
                  setState(() {
                    widget.cubit.removeContact(contact);
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildContactAmountCard(Contact contact, int index) {
    final isLastContact = index == widget.cubit.selectedContacts.length - 1;
    final focusNode = index < _focusNodes.length ? _focusNodes[index] : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4, top: 8),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Card(
            elevation: 0.4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: AppColors.lightBlue,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              contact.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              contact.phoneNumber,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: AmountInput(
                          label: 'Montant',
                          focusNode: focusNode,
                          textInputAction: isLastContact
                              ? TextInputAction.done
                              : TextInputAction.next,
                          onFieldSubmitted: isLastContact
                              ? null
                              : () {
                                  if (index + 1 < _focusNodes.length) {
                                    _focusNodes[index + 1].requestFocus();
                                  }
                                },
                          initialAmount: widget.cubit.getContactAmount(
                            contact.phoneNumber,
                          ),
                          onChanged: (amount) {
                            widget.cubit.setContactAmount(
                              contact.phoneNumber,
                              amount,
                            );
                            setState(() {}); // Refresh to update summary
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: -8,
            right: -8,
            child: GestureDetector(
              onTap: () => _removeContactWithAnimation(contact, index),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(Icons.close, color: Colors.red, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _removeContactWithAnimation(Contact contact, int index) {
    widget.cubit.removeContact(contact);
    setState(() {});
  }
}
