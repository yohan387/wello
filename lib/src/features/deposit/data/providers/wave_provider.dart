part of 'interface.dart';

class WaveDepositProvider implements IDepositProvider {
  ProviderMetaData? _metaData;

  @override
  ProviderMetaData? get metaData => _metaData;

  @override
  set metaData(ProviderMetaData metaData) {
    _metaData = metaData;
  }

  @override
  bool canHandle(DepositRequest request) {
    return request.providerName == metaData?.name;
  }

  @override
  Future<WaveDepositResult> processDeposit(DepositRequest request) {
    // TODO: implement processDeposit
    throw UnimplementedError();
  }

  @override
  Future<bool> cancelPayment(String transactionID) {
    // TODO: implement cancelPayment
    throw UnimplementedError();
  }
}

class WaveDepositResult extends TransactionResult {
  final String launchUrl;
  WaveDepositResult({
    required super.status,
    required super.transactionId,
    required this.launchUrl,
  });
}
