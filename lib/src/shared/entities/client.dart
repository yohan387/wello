import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/common/others/extenstions.dart';

class Client extends Equatable {
  final String? id;
  final String lastName;
  final String firstNames;
  final bool iskYCStatusOk;

  const Client({
    this.id,
    required this.lastName,
    required this.firstNames,
    required this.iskYCStatusOk,
  });

  @override
  List<Object?> get props => [id, lastName, firstNames, iskYCStatusOk];

  String get getFullName {
    return "${firstNames.capitalizeFirstLetters()} ${lastName.capitalizeFirstLetters()}";
  }
}
