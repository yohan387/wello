import 'package:welloo_sdk/src/common/enums/transaction_status.dart';
import 'package:welloo_sdk/src/common/interfaces/provider_meta_data.dart';

class IWelloBackendService {
  Stream<TransactionStatus> getTransactionStatus(String transactionId) async* {
    // Simulate a network call to fetch transaction status
    await Future.delayed(const Duration(seconds: 1));
    yield TransactionStatus.succeeded; // Assume the transaction is successful
  }

  Future<List<ProviderMetaData>> fetchDepositProviders() async {
    // Simulate fetching provider metadata from a backend service
    await Future.delayed(const Duration(seconds: 1));
    return [
      ProviderMetaData(name: "Wave", displayName: "Wave Payment"),
      ProviderMetaData(name: "MTN", displayName: "MTN Mobile Money"),
    ];
  }
}
