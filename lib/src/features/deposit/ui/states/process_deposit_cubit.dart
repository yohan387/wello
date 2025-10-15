import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/common/dto/request.dart';
import 'package:welloo_sdk/src/common/entities/transaction_result.dart';
import 'package:welloo_sdk/src/common/errors/error.dart';
import 'package:welloo_sdk/src/features/deposit/data/repo/deposit_repo.dart';

sealed class ProcessDepositState extends Equatable {
  const ProcessDepositState();

  @override
  List<Object> get props => [];
}

class ProcessDepositInitial extends ProcessDepositState {
  const ProcessDepositInitial();
}

class ProcessDepositLoading extends ProcessDepositState {
  const ProcessDepositLoading();
}

class ProcessDepositSuccess extends ProcessDepositState {
  final TransactionResult result;
  const ProcessDepositSuccess(this.result);

  @override
  List<Object> get props => [result];
}

class ProcessDepositFailure extends ProcessDepositState {
  final Failure failure;

  const ProcessDepositFailure(this.failure);

  @override
  List<Object> get props => [failure];
}

class ProcessDepositCubit extends Cubit<ProcessDepositState> {
  final IDepositRepo _repo;

  ProcessDepositCubit(this._repo) : super(const ProcessDepositInitial());

  Future<void> call(DepositRequest request) async {
    emit(const ProcessDepositLoading());
    final result = await _repo.processDeposit(request);
    result.fold(
      (failure) => emit(ProcessDepositFailure(failure)),
      (sdkResult) => emit(ProcessDepositSuccess(sdkResult)),
    );
  }
}
