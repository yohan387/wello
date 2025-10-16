import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/common/constants/constants.dart';
import 'package:welloo_sdk/src/common/entities/transaction_type.dart';
import 'package:welloo_sdk/src/common/entities/wallet.dart';
import 'package:welloo_sdk/src/common/others/extenstions.dart';
import 'package:welloo_sdk/src/common/widgets/stepper.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showQrPage;
  final bool showDetailsPage;
  final TransactionType transactionType;
  final Wallet? wallet;
  final List<String> stepsLabels;
  final int currentPageIndex;

  const CustomAppBar({
    super.key,
    this.showQrPage = false,
    this.showDetailsPage = false,
    required this.transactionType,
    required this.wallet,
    this.stepsLabels = const [],
    required this.currentPageIndex,
  });

  @override
  Size get preferredSize => Size.fromHeight(!showQrPage ? 74 : 56);

  int get totalSteps => stepsLabels.length;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: !showQrPage ? 74 : 56,
      backgroundColor: AppColors.main,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      iconTheme: const IconThemeData(color: AppColors.white),
      title: _buildTitle(),
    );
  }

  Widget _buildTitle() {
    return showQrPage || showDetailsPage
        ? Padding(
            padding: const EdgeInsets.only(right: 58),
            child: Center(
              child: Image.asset(
                '${AppImagePath.providers}finapay.png',
                package: "finapay_sdk",
                height: 32,
                width: 32,
              ),
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    transactionType.label,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (wallet != null)
                    Text(
                      wallet!.phoneNumber!.maskPhone(),
                      style: const TextStyle(
                        color: AppColors.second,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
              if (!showDetailsPage && stepsLabels.isNotEmpty) ...[
                const SizedBox(height: 6),
                StepperNumber(
                  currentPageIndex: currentPageIndex,
                  totalSteps: totalSteps,
                ),
                const SizedBox(height: 6),
                _buildStepperLabel(),
              ],
            ],
          );
  }

  Widget _buildStepperLabel() {
    String label(int index) {
      return stepsLabels[index];
    }

    final bool isLastStep = currentPageIndex == totalSteps - 1;

    return Text(
      label(currentPageIndex),
      textAlign: isLastStep ? TextAlign.center : TextAlign.start,
      style: const TextStyle(fontSize: 14, color: AppColors.white),
    );
  }
}
