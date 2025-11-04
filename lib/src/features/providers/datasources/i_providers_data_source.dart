import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';

abstract class IProvidersDataSource {
  Future<List<ProviderMetadata>> getProvidersMetaData({
    required String token,
    required TransactionType transactionType,
  });
}
