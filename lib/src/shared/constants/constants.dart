import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/phone_criteria.dart';

final List<PhoneCriteria> kCriteriaList = [
  PhoneCriteria(
    countryCode: '225',
    phonePrefixes: ['01', '05', '07'],
    phoneLength: 10,
  ),
  PhoneCriteria(
    countryCode: null,
    phonePrefixes: ['01', '05', '07'],
    phoneLength: 8,
  ),
];

abstract class AppErrorStatusCode {
  static const int api = 1000;
  static const int localStorage = 2000;
  static const int network = 3000;
  static const int internal = 4000;
  static const int socket = 6000;
  static const int invalideToken = 6000;
}

abstract class AppColors {
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color main = Color(0xFF12033A);
  static const Color mainVariant2 = Color.fromARGB(255, 58, 5, 102);
  static const Color second = Color.fromARGB(255, 153, 2, 158);
  static const Color blue = Color.fromARGB(255, 36, 148, 252);
  static const Color lightBlue = Color.fromARGB(255, 245, 242, 247);
  static const Color lightBlue2 = Color.fromARGB(255, 249, 241, 250);
  static const Color transparent = Colors.transparent;
  static const Color orange = Color.fromARGB(255, 182, 67, 1);
  static const Color yellow = Color.fromARGB(255, 207, 190, 33);
  static const Color green = Color.fromARGB(255, 7, 56, 22);
  static const Color red = Colors.red;
  static const Color grey = Colors.grey;
}

abstract class TransactionsType {
  static const String payment = "Paiement";
  static const String deposit = "Dépôt";
  static const String transfert = "Transfert";
  static const String qrPage = "qr";
  static const String transactionDetails = "Détails transaction";
}

abstract class AppPadding {
  static const double small = 4;
  static const double normal = 8;
  static const double large = 12;
  static const double xl = 16;
  static const double xxl = 32;
}

class AppSize {
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }
}

abstract class ProvidersCode {
  static const String mtn = "OP002";
  static const String moov = "OP003";
  static const String welloo = "OP005";
  static const String wave = "OP004";
  static const String orange = "OP001";
}

class AppRadius {
  static const double normal = 8;
  static const double large = 16;
  static const double xl = 24;
  static const double xxl = 32;
}
