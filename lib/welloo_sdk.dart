import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/common/entities/transaction_result.dart';
import 'package:welloo_sdk/src/common/others/dependencies_injections.dart';
import 'package:welloo_sdk/src/common/others/enums.dart';
import 'package:welloo_sdk/src/common/repositories/common_repo.dart';
import 'package:welloo_sdk/src/features/deposit/ui/pages/deposit_page.dart';
import 'package:welloo_sdk/src/main_app.dart';

class WellooSdk {
  static bool _initialized = false;

  WellooSdk._internal();

  factory WellooSdk() {
    if (!_initialized) {
      throw Exception(
        "WellooSdk must be initialized. Call WellooSdk.init() first.",
      );
    }
    return WellooSdk._internal();
  }

  static Future<void> init() async {
    if (!_initialized) {
      await Dependencies.init();
      _initialized = true;
    }
  }

  Future<bool> registerClientWallet({
    required String accessToken,
    required String refreshToken,
  }) async {
    final commonRepo = sl<ICommonRepo>();
    final result = await commonRepo.registerClientWallet(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    return result.fold((failure) => false, (r) => true);
  }

  Future<TransactionResult> initDeposit({required BuildContext context}) async {
    final result = await Navigator.of(context).push<TransactionResult>(
      MaterialPageRoute(
        builder: (_) => const MainSdkWrapper(child: DepositPage()),
      ),
    );

    return result ??
        TransactionResult(
          transactionId: "dummy_id",
          status: TransactionStatus.canceled,
        );
  }

  Future<TransactionResult> initWithdraw({
    required BuildContext context,
  }) async {
    return TransactionResult(
      transactionId: "dummy_id",
      status: TransactionStatus.failed,
    );
  }

  Future<TransactionResult> initPayment({required BuildContext context}) async {
    return TransactionResult(
      transactionId: "dummy_id",
      status: TransactionStatus.failed,
    );
  }

  Future<TransactionResult> initTransfert({
    required BuildContext context,
  }) async {
    return TransactionResult(
      transactionId: "dummy_id",
      status: TransactionStatus.failed,
    );
  }

  Future<void> showQrCode({required BuildContext context}) async {}
}
