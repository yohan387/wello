import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/common/entities/client.dart';

class Wallet extends Equatable {
  final String id;
  final String? token;
  final String? phoneNumber;
  final String? userId;
  final String? currency;
  final int? balance;
  final bool isPublicWallet;
  final String? serviceKey;
  final Client? client;

  const Wallet({
    required this.id,
    this.token,
    this.phoneNumber,
    this.userId,
    this.currency,
    this.balance,
    this.isPublicWallet = true,
    this.serviceKey,
    required this.client,
  });

  @override
  List<Object?> get props => [
    id,
    token,
    phoneNumber,
    userId,
    userId,
    balance,
    isPublicWallet,
    serviceKey,
    client,
  ];
}
