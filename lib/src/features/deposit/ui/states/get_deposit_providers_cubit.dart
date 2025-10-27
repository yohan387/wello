import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:welloo_sdk/src/common/interfaces/provider_meta_data.dart';
import 'package:welloo_sdk/src/features/deposit/data/repo/deposit_repo.dart';

sealed class GetDepositProvidersState extends Equatable {
  const GetDepositProvidersState();

  @override
  List<Object> get props => [];
}

final class GetDepositProvidersInitial extends GetDepositProvidersState {
  const GetDepositProvidersInitial();
}

final class GetDepositProvidersLoading extends GetDepositProvidersState {
  const GetDepositProvidersLoading();
}

final class GetDepositProvidersSuccess extends GetDepositProvidersState {
  final List<ProviderMetaData> updatedProviders;

  const GetDepositProvidersSuccess(this.updatedProviders);

  @override
  List<Object> get props => [updatedProviders];
}

final class GetDepositProvidersFailure extends GetDepositProvidersState {
  final String message;

  const GetDepositProvidersFailure({required this.message});

  @override
  List<Object> get props => [message];
}

class GetDepositProvidersCubit extends Cubit<GetDepositProvidersState> {
  final IDepositRepo _repo;
  GetDepositProvidersCubit(this._repo)
    : super(const GetDepositProvidersInitial());

  Future<void> call() async {
    emit(const GetDepositProvidersLoading());

    try {
      // Ensure repository is initialized before accessing providers
      if (!_repo.isInitialized) {
        await _repo.initialize();
      }

      final providersMetaData = _repo.availableProviders;

      if (providersMetaData.isEmpty) {
        emit(const GetDepositProvidersSuccess([]));
        return;
      }

      emit(GetDepositProvidersSuccess(providersMetaData));
    } catch (e) {
      emit(
        GetDepositProvidersFailure(
          message: 'Failed to load providers: ${e.toString()}',
        ),
      );
    }
  }
}
