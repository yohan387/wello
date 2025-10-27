import 'package:equatable/equatable.dart';

class Contact extends Equatable {
  final String name;
  final String number;
  final String? providerCode;

  const Contact({required this.name, required this.number, this.providerCode});

  String get firstName => name.split(" ").first;
  String get lastName => name.split(" ")[1];

  Contact copyWith({String? name, String? number, String? providerCode}) {
    return Contact(
      name: name ?? this.name,
      number: number ?? this.number,
      providerCode: providerCode ?? this.providerCode,
    );
  }

  @override
  List<Object?> get props => [name, number];
}
