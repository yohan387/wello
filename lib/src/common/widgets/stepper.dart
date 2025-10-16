import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/common/constants/constants.dart';

class StepperNumber extends StatelessWidget {
  final int _totalSteps;
  final int _currentPageIndex;

  const StepperNumber({
    super.key,
    required int totalSteps,
    required int currentPageIndex,
  }) : _totalSteps = totalSteps,
       _currentPageIndex = currentPageIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.start,
      children: List.generate(_totalSteps, (index) {
        final isActive = _currentPageIndex == index;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 6,
                  backgroundColor: isActive
                      ? AppColors.second
                      : Colors.grey[300],
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 8,
                      color: isActive ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (index < _totalSteps - 1)
              Container(
                width: 8,
                height: 1,
                color: Colors.grey[400],
                margin: const EdgeInsets.symmetric(horizontal: 6),
              ),
          ],
        );
      }),
    );
  }
}
