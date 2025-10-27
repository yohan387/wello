import 'dart:convert';
import 'package:welloo_sdk/src/common/entities/client.dart';

class ClientModel extends Client {
  const ClientModel({
    super.id,
    required super.lastName,
    required super.firstNames,
    required super.iskYCStatusOk,
  });

  factory ClientModel.fromClient(Client client) {
    return ClientModel(
      id: client.id,
      lastName: client.lastName,
      firstNames: client.firstNames,
      iskYCStatusOk: client.iskYCStatusOk,
    );
  }

  Client toClient() {
    return Client(
      id: id,
      lastName: lastName,
      firstNames: firstNames,
      iskYCStatusOk: iskYCStatusOk,
    );
  }

  Map<String, dynamic> toLocalMap() {
    return <String, dynamic>{
      'id': id,
      'lastName': lastName,
      'firstNames': firstNames,
      'iskYCStatusOk': iskYCStatusOk,
    };
  }

  factory ClientModel.fromRemoteMap(Map<String, dynamic> json) {
    return ClientModel(
      id: json['id'],
      lastName: json['nom'],
      firstNames: json['prenoms'],
      iskYCStatusOk: json['statusKyc']?['libelle'] == 'OK',
    );
  }

  factory ClientModel.fromLocalMap(Map<String, dynamic> map) {
    return ClientModel(
      id: map['id'] as String,
      lastName: map['lastName'] as String,
      firstNames: map['firstNames'] as String,
      iskYCStatusOk: map['iskYCStatusOk'] == 'OK',
    );
  }

  String toJson() => json.encode(toLocalMap());

  factory ClientModel.fromLocalJson(String source) =>
      ClientModel.fromLocalMap(json.decode(source) as Map<String, dynamic>);
}
