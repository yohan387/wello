import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/shared/entities/phone_criteria.dart';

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

class AppErrorStatusCode {
  static const int api = 1000;
  static const int localStorage = 2000;
  static const int network = 3000;
  static const int internal = 4000;
  static const int socket = 6000;
  static const int invalideToken = 6000;
}

class AppColors {
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color main = Color(0xFF12033A);
  static const Color mainVariant2 = Color(0xFF150455);
  static const Color second = Color(0xFF2460FC);
  static const Color blue = Color.fromARGB(255, 36, 148, 252);
  static const Color lightBlue = Color.fromARGB(255, 242, 244, 247);
  static const Color lightBlue2 = Color(0xFFF1F3FA);
  static const Color transparent = Colors.transparent;
  static const Color orange = Color.fromARGB(255, 182, 67, 1);
  static const Color yellow = Color.fromARGB(255, 207, 190, 33);
  static const Color green = Color.fromARGB(255, 7, 56, 22);
  static const Color red = Colors.red;
  static const Color grey = Colors.grey;
}

class TransactionsType {
  static const String payment = "Paiement";
  static const String deposit = "Dépôt";
  static const String withdraw = "Retrait";
  static const String transfert = "Transfert";
  static const String qrPage = "qr";
  static const String transactionDetails = "Détails transaction";
}

class AppPadding {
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

class ProvidersCode {
  static const String mtn = "OP002";
  static const String moov = "OP003";
  static const String finapay = "OP005";
  static const String wave = "OP004";
  static const String orange = "OP001";
}

// // Online
// class ApiUrl {
//   static const String finapayService =
//       "https://api-transaction-dev.finapay.net/api/service-transaction/v2";
//   static const String orangeService = "http://192.168.88.12:8003";

//   static const String mtnService = "https://partnerapi-dev.finapay.net/mtn/mtn";
//   static const String moovService = "http://192.168.88.12:8003";
// }

class AppImagePath {
  static const String base = "lib/core/assets/";
  static const String providers = "lib/core/assets/providers/";
}

class AppEmptySpace {
  static const Spacer space = Spacer();

  static const SizedBox verticalSmall = SizedBox(height: 4);
  static const SizedBox verticalNormal = SizedBox(height: 8);
  static const SizedBox verticalLarge = SizedBox(height: 12);
  static const SizedBox verticalXl = SizedBox(height: 16);
  static const SizedBox horizontalSmall = SizedBox(width: 4);
  static const SizedBox horizontalNormal = SizedBox(width: 8);
  static const SizedBox horizontalLarge = SizedBox(width: 12);
  static const SizedBox horizontalXl = SizedBox(width: 16);
}

class AppRadius {
  static const double normal = 8;
  static const double large = 16;
  static const double xl = 24;
  static const double xxl = 32;
}
