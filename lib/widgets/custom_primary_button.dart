import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:flutter/material.dart';

class CustomPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;

  const CustomPrimaryButton({
    super.key,
    required this.text,
    this.onTap,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;

    // Desktop/web pe width bahut badi hoti hai — font bounce se bachne ke liye clamp
    final double fontSize = (width * 0.042).clamp(14.0, 18.0);
    final double btnHeight = (height * 0.06).clamp(48.0, 56.0);
    final double loaderSize = (height * 0.025).clamp(18.0, 24.0);

    return SizedBox(
      width: double.infinity,
      height: btnHeight,
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.primaryRed,
          disabledBackgroundColor: (backgroundColor ?? AppColors.primaryRed)
              .withValues(alpha: 0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(width * 0.03),
          ),
        ),
        child: isLoading
            ? SizedBox(
                height: loaderSize,
                width: loaderSize,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                text,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: textColor ?? Colors.white,
                  fontSize: fontSize,
                ),
              ),
      ),
    );
  }
}
