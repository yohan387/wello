import 'package:flutter_bloc/flutter_bloc.dart';

class TransactionStepCubit extends Cubit<int> {
  TransactionStepCubit() : super(0);

  void setStep(int step) => emit(step);
}
