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

      if (!_providerRepo.isInitialized) {
        await _providerRepo.initialize();
      }

      final providers = _providerRepo.getProvidersFor(_transactionType);

      if (providers.isEmpty) {
        emit(ProvidersError('No providers available for ${_transactionType.label}'));
      } else {
        emit(ProvidersLoaded(providers));
      }
    } catch (e) {
      emit(ProvidersError('Failed to load providers: ${e.toString()}'));
    }
  }

  Future<void> refreshProviders() async {
    emit(ProvidersLoading());

    try {

      await _providerRepo.refresh();

      final providers = _providerRepo.getProvidersFor(_transactionType);

      if (providers.isEmpty) {
        emit(ProvidersError('No providers available for ${_transactionType.label}'));
      } else {
        emit(ProvidersLoaded(providers));
      }
    } catch (e) {
      emit(ProvidersError('Failed to refresh providers: ${e.toString()}'));
    }
  }
}
