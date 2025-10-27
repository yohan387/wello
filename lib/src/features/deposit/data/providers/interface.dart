import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/common/dto/request.dart';
import 'package:welloo_sdk/src/common/errors/error.dart';
import 'package:welloo_sdk/src/common/interfaces/base_provider.dart';
import 'package:welloo_sdk/src/common/interfaces/provider_meta_data.dart';
import 'package:welloo_sdk/src/common/entities/transaction_result.dart';
import 'package:welloo_sdk/src/common/others/enums.dart';
import 'package:welloo_sdk/src/common/others/mixins.dart';
import 'package:welloo_sdk/src/common/others/utils.dart';

part 'wave_service.dart';

/// Deposit provider interface - extends base transaction provider
abstract class IDepositService {
  ProviderMetaData? get metaData;
  set metaData(ProviderMetaData metaData);
  bool canHandle(DepositRequest request);

  /// Process deposit transaction
  Future<DepositResult> processDeposit(DepositRequest request);
}

/// Mixin to provide default implementations of ITransactionProvider methods
mixin DepositServiceMixin implements IDepositService, ITransactionProvider<DepositRequest, DepositResult> {
  @override
  Future<DepositResult> process(DepositRequest request) => processDeposit(request);

  @override
  Future<bool> cancel(String transactionId) async {
    // Default implementation - can be overridden by providers
    return false;
  }
}
