import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';

part 'providers_state.dart';

class ProvidersCubit extends Cubit<ProvidersState> {
  final ProviderRepository _providerRepo;
  final TransactionType _transactionType;

  ProvidersCubit({
    required ProviderRepository providerRepo,
    required TransactionType transactionType,
  })  : _providerRepo = providerRepo,
        _transactionType = transactionType,
        super(ProvidersInitial());

  TransactionType get transactionType => _transactionType;

  Future<void> loadProviders() async {
    emit(ProvidersLoading());

    try {
      log('ProvidersCubit: Loading providers for ${_transactionType.label}');

      if (!_providerRepo.isInitialized) {
        await _providerRepo.initialize();
      }

      final providers = _providerRepo.getProvidersFor(_transactionType);

      if (providers.isEmpty) {
        emit(ProvidersError('No providers available for ${_transactionType.label}'));
      } else {
        log('ProvidersCubit: Loaded ${providers.length} providers');
        emit(ProvidersLoaded(providers));
      }
    } catch (e) {
      log('ProvidersCubit: Failed to load providers: $e');
      emit(ProvidersError('Failed to load providers: ${e.toString()}'));
    }
  }

  Future<void> refreshProviders() async {
    emit(ProvidersLoading());

    try {
      log('ProvidersCubit: Refreshing providers');

      await _providerRepo.refresh();

      final providers = _providerRepo.getProvidersFor(_transactionType);

      if (providers.isEmpty) {
        emit(ProvidersError('No providers available for ${_transactionType.label}'));
      } else {
        log('ProvidersCubit: Refreshed ${providers.length} providers');
        emit(ProvidersLoaded(providers));
      }
    } catch (e) {
      log('ProvidersCubit: Failed to refresh providers: $e');
      emit(ProvidersError('Failed to refresh providers: ${e.toString()}'));
    }
  }
}
