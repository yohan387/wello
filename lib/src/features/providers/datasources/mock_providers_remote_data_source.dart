import 'dart:developer';
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

class MockProvidersRemoteDataSource {
  Future<List<ProviderMetadata>> getProvidersMetaData({
    required String token,
    required TransactionType transactionType,
  }) async {
    log(
      'MockProvidersRemoteDataSource: Returning mock providers for ${transactionType.label}',
    );

    await Future.delayed(const Duration(milliseconds: 300));

    final allProviders = [
      ProviderMetadata(
        code: ProvidersCode.welloo,
        displayName: 'Wello',
        logoUrl:
            'https://statictest.lis-moi.com/static/finapay-1750175915591-520691170.png',
        capabilities: {TransactionType.transfer},
        fees: 0.0,
        commission: 0.0,
        usePercentageForCommission: false,
        isAvailable: true,
        phoneNumberPrefixes: [],
      ),
      ProviderMetadata(
        code: ProvidersCode.wave,
        displayName: 'Wave',
        logoUrl:
            'https://statictest.lis-moi.com/static/wave-1750175984707-498277623.png',
        capabilities: {TransactionType.deposit, TransactionType.transfer},
        fees: 100.0,
        commission: 50.0,
        usePercentageForCommission: false,
        isAvailable: true,
        phoneNumberPrefixes: ['05', '07'],
      ),
      ProviderMetadata(
        code: ProvidersCode.mtn,
        displayName: 'MTN Mobile Money',
        logoUrl:
            'https://statictest.lis-moi.com/static/mtn-1750175953271-365821622.png',
        capabilities: {TransactionType.deposit, TransactionType.payment},
        fees: 150.0,
        commission: 75.0,
        usePercentageForCommission: true,
        isAvailable: true,
        phoneNumberPrefixes: ['05', '06'],
      ),
    ];

    return allProviders
        .where((provider) => provider.capabilities.contains(transactionType))
        .toList();
  }
}
