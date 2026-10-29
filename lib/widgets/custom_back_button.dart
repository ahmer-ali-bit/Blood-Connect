import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:flutter/material.dart';

class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final width = Responsive.mobileSize(context).width;

    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
      },
      child: Icon(Icons.arrow_back_outlined, size: width * 0.06, color: AppColors.primaryNavy),
    );
  }
}
