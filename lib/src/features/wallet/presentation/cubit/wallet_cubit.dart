import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/features/wallet/domain/usecases/get_wallet_balance_usecase.dart';
import 'package:welloo_sdk/src/features/wallet/domain/usecases/refresh_wallet_usecase.dart';

part 'wallet_state.dart';

/// Cubit pour gérer l'état du Wallet
class WalletCubit extends Cubit<WalletState> {
  final GetWalletBalanceUseCase _getBalance;
  final RefreshWalletUseCase _refreshWallet;

  WalletCubit({
    required GetWalletBalanceUseCase getBalance,
    required RefreshWalletUseCase refreshWallet,
  })  : _getBalance = getBalance,
        _refreshWallet = refreshWallet,
        super(WalletInitial());

  /// Charge le wallet (depuis cache ou API selon forceRefresh)
  Future<void> loadWallet({bool forceRefresh = false}) async {
    emit(WalletLoading());

    final result = await _getBalance(forceRefresh: forceRefresh);

    result.fold(
      (failure) => emit(WalletError(failure.userMessage)),
      (wallet) => emit(WalletLoaded(wallet)),
    );
  }

  /// Rafraîchit le wallet depuis l'API
  Future<void> refreshWallet() async {
    // Garder l'ancien état pendant le refresh si possible
    final currentState = state;

    final result = await _refreshWallet();

    result.fold(
      (failure) {
        // Si erreur, retourner à l'ancien état si c'était un WalletLoaded
        if (currentState is WalletLoaded) {
          emit(currentState);
        } else {
          emit(WalletError(failure.userMessage));
        }
      },
      (wallet) => emit(WalletLoaded(wallet)),
    );
  }

  /// Réinitialise l'état
  void reset() {
    emit(WalletInitial());
  }
}
