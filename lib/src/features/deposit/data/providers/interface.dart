import 'dart:convert';

import 'package:welloo_sdk/src/common/dto/request.dart';
import 'package:welloo_sdk/src/common/errors/error.dart';
import 'package:welloo_sdk/src/common/interfaces/provider_meta_data.dart';
import 'package:welloo_sdk/src/common/entities/transaction_result.dart';
import 'package:welloo_sdk/src/common/others/enums.dart';
import 'package:welloo_sdk/src/common/others/mixins.dart';
import 'package:welloo_sdk/src/common/others/utils.dart';

part 'wave_service.dart';

sealed class IDepositService {
  ProviderMetaData? get metaData;

  set metaData(ProviderMetaData metaData);

  bool canHandle(DepositRequest request);

  Future<WaveDepositResult> processDeposit(DepositRequest request);
}
