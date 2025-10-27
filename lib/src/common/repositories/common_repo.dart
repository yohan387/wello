import 'package:welloo_sdk/src/common/entities/wallet.dart';
import 'package:welloo_sdk/src/common/others/connection_checker.dart';
import 'package:welloo_sdk/src/common/others/mixins.dart';
import 'package:welloo_sdk/src/common/others/typedefs.dart';
import 'package:welloo_sdk/src/common/services/backend_service.dart';
import 'package:welloo_sdk/src/common/services/local/local_data_source.dart';

abstract interface class ICommonRepo {
  FutureResult<Wallet> regsiterClientWallet({
    required String accessToken,
    required String refreshToken,
  });
}

class CommonRepo with BaseRepoMixin implements ICommonRepo {
  final IConnectionChecker _connectionChecker;
  final IWelloBackendService _remoteDataSource;
  final ILocaDataSource _locaDataSource;

  CommonRepo({
    required IConnectionChecker connectionChecker,
    required IWelloBackendService remoteDataSource,
    required ILocaDataSource locaDataSource,
  }) : _connectionChecker = connectionChecker,
       _remoteDataSource = remoteDataSource,
       _locaDataSource = locaDataSource;

  @override
  FutureResult<Wallet> regsiterClientWallet({
    required String accessToken,
    required String refreshToken,
  }) {
    return executeWithConnectionCheck(_connectionChecker, () async {
      throw UnimplementedError();
      // final client = sl<AuthClientRequest>();
      // client.accessToken = authParams.accessToken;
      // client.refreshToken = authParams.refreshToken;

      // final walletModel = await _remoteDataSource.getClientWalletInfos(
      //   authParams.accessToken,
      // );

      // await _locaDataSource.deleteExistingClientWalletInfos();

      // await _locaDataSource.setClientWalletInfos(walletModel);

      // return walletModel.toEntity();
    });
  }
}
