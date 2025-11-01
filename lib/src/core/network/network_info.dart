import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:welloo_sdk/src/core/network/i_network_info.dart';

class NetworkInfo implements INetworkInfo {
  final Connectivity _connectivity;

  NetworkInfo(this._connectivity);

  @override
  Future<bool> get isConnected async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return !connectivityResult.contains(ConnectivityResult.none);
  }
}
