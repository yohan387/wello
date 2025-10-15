import 'package:welloo_sdk/src/common/dto/request.dart';
import 'package:welloo_sdk/src/common/interfaces/provider_meta_data.dart';
import 'package:welloo_sdk/src/common/entities/transaction_result.dart';

part 'wave_provider.dart';

sealed class IDepositProvider {
  ProviderMetaData? get metaData;

  set metaData(ProviderMetaData metaData);

  bool canHandle(DepositRequest request);

  Future<WaveDepositResult> processDeposit(DepositRequest request);

  Future<bool> cancelPayment(String transactionID);
}
