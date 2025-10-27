import 'package:equatable/equatable.dart';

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
    return "${_capitalize(firstNames)} ${_capitalize(lastName)}";
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
}
