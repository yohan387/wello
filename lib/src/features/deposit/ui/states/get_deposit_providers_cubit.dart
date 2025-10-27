import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:welloo_sdk/src/common/errors/error.dart';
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
  final Failure failure;

  const GetDepositProvidersFailure(this.failure);

  @override
  List<Object> get props => [failure];
}

class GetDepositProvidersCubit extends Cubit<GetDepositProvidersState> {
  final IDepositRepo _repo;
  GetDepositProvidersCubit(this._repo) : super(GetDepositProvidersInitial());

  Future<void> call() async {
    emit(const GetDepositProvidersLoading());
    final providersMetaData = _repo.availableProviders;

    emit(GetDepositProvidersSuccess(providersMetaData));
  }
}
