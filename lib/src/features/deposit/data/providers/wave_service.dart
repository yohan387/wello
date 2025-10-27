part of 'interface.dart';

const String _waveServiceBaseUrl =
    "https://api-transaction-dev.finapay.net/api/service-transaction/v2";

class WaveDepositService with ApiMixin, DepositServiceMixin implements IDepositService {
  final http.Client _httpClient;
  ProviderMetaData? _metaData;

  WaveDepositService({required http.Client httpClient})
      : _httpClient = httpClient;

  @override
  http.Client get httpClient => _httpClient;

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
  Future<DepositResult> processDeposit(DepositRequest request) {
    return sendRequest(
      method: ApiMethod.post,
      url: "$_waveServiceBaseUrl/deposit",
      additionnalHeaders: {'idempotency-key': generateIdempotencyKey()},
      body: {
        "wallet": request.senderPhoneNumber,
        "operator": "wave-ci",
        "restrict_payer_mobile": "+225${request.receiverPhoneNumber}",
        "montant_a_debiter_operateur": request.sentAmount,
        "error_url": "",
        "success_url": "",
      },
      responseHandler: (response) {
        final Map<String, dynamic> jsonResponse = json.decode(
          utf8.decode(response),
        );

        final String? transactionid = jsonResponse["reference"] as String?;
        final String? waveLauchUrl =
            jsonResponse["payload"]["launch_url"] as String?;

        if (transactionid == null || waveLauchUrl == null) {
          throw ApiException(
            message: "Impossible d'initier la transaction",
            description:
                "Erreur de l'API MTN : Pas de référence de transaction",
            statusCode: 500,
          );
        }

        return WaveDepositResult(
          status: TransactionStatus.inProgress,
          transactionId: transactionid,
          launchUrl: waveLauchUrl,
        );
      },
    );
  }
}
