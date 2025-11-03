import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

class TransactionStatusCheckPage extends StatefulWidget {
  final String transactionId;
  final WaveProviderService waveService;

  const TransactionStatusCheckPage({
    super.key,
    required this.transactionId,
    required this.waveService,
  });

  @override
  State<TransactionStatusCheckPage> createState() =>
      _TransactionStatusCheckPageState();
}

class _TransactionStatusCheckPageState
    extends State<TransactionStatusCheckPage> {
  bool _isLoading = true;
  TransactionResult? _result;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    try {
      final result =
          await widget.waveService.checkDepositStatus(widget.transactionId);

      if (!mounted) return;

      setState(() {
        _result = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vérification de la transaction'),
        backgroundColor: AppColors.main,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: _isLoading
              ? _buildLoadingState()
              : _errorMessage != null
                  ? _buildErrorState()
                  : _buildResultState(),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(),
        SizedBox(height: 16),
        Text(
          'Vérification du statut de la transaction...',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error, color: Colors.red, size: 64),
        const SizedBox(height: 16),
        const Text(
          'Erreur lors de la vérification',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          _errorMessage ?? 'Une erreur inattendue s\'est produite',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _isLoading = true;
                  _errorMessage = null;
                });
                _checkStatus();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mainVariant2,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  TransactionResult.failed(_errorMessage ?? 'Erreur'),
                );
              },
              child: const Text('Fermer'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResultState() {
    if (_result == null) {
      return const Text('Aucun résultat disponible');
    }

    final isSuccess = _result!.status == TransactionStatus.succeeded;
    final isPending = _result!.status == TransactionStatus.inProgress ||
        _result!.status == TransactionStatus.pending;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          isSuccess
              ? Icons.check_circle
              : isPending
                  ? Icons.hourglass_empty
                  : Icons.error,
          color: isSuccess
              ? Colors.green
              : isPending
                  ? Colors.orange
                  : Colors.red,
          size: 64,
        ),
        const SizedBox(height: 16),
        Text(
          isSuccess
              ? 'Transaction réussie !'
              : isPending
                  ? 'Transaction en cours'
                  : 'Transaction échouée',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Transaction ID: ${_result!.transactionId}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 8),
        Text(
          'Statut: ${_result!.status.name}',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        if (isPending) ...[
          const Text(
            'La transaction est toujours en cours de traitement',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _isLoading = true;
              });
              _checkStatus();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Actualiser'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mainVariant2,
              foregroundColor: Colors.white,
            ),
          ),
        ] else
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, _result);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mainVariant2,
              foregroundColor: Colors.white,
              minimumSize: const Size(200, 50),
            ),
            child: const Text('OK'),
          ),
      ],
    );
  }
}
