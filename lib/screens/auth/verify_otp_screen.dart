import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/auth/verify_otp_provider.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:blood_connect/widgets/custom_primary_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pinput/pinput.dart';

class VerifyOtpScreen extends StatelessWidget {
  const VerifyOtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VerifyOtpProvider(),
      child: const _VerifyOtpView(),
    );
  }
}

class _VerifyOtpView extends StatelessWidget {
  const _VerifyOtpView();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.watch<VerifyOtpProvider>();

    // 🎨 OTP Box Design (Pinput Theme)
    final defaultPinTheme = PinTheme(
      width: width * 0.12,
      height: width * 0.14,
      textStyle: TextStyle(
        fontSize: width * 0.055,
        color: AppColors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        border: Border.all(color: AppColors.borderGrey, width: 1.5),
        borderRadius: BorderRadius.circular(width * 0.03),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppColors.primaryRed, width: 2),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        color: AppColors.backgroundWhite,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundOffWhite,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Responsive.maxContentWidth),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 1️⃣ Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const CustomBackButton(),
                        Text(
                          'Verify OTP',
                          style: TextStyle(
                            fontSize: width * 0.05,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(width: width * 0.1),
                      ],
                    ),

                    SizedBox(height: height * 0.08),

                    // 2️⃣ Title & Subtitle
                    Text(
                      'Enter OTP',
                      style: TextStyle(
                        fontSize: width * 0.058,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: height * 0.015),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: width * 0.035,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                        children: const [
                          TextSpan(text: 'We have sent a 6-digit code to\n'),
                          TextSpan(
                            text: '+92 312 345678',
                            style: TextStyle(
                              color: AppColors.primaryRed,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: height * 0.05),

                    // 3️⃣ Pinput OTP Boxes Widget
                    Pinput(
                      length: 6,
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: focusedPinTheme,
                      submittedPinTheme: submittedPinTheme,
                      showCursor: true,
                      cursor: Container(
                        width: width * 0.005,
                        height: height * 0.03,
                        color: AppColors.primaryRed,
                      ),
                      onChanged: provider.setOtp,
                      onCompleted: (pin) {
                        context.read<VerifyOtpProvider>().verifyAndContinue(
                          context,
                        );
                      },
                    ),

                    SizedBox(height: height * 0.05),

                    // 4️⃣ Resend Timer Logic
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          provider.isTimerActive
                              ? 'Resend OTP in '
                              : "Didn't receive code? ",
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: width * 0.035,
                          ),
                        ),
                        GestureDetector(
                          onTap: provider.isTimerActive
                              ? null
                              : () => context.read<VerifyOtpProvider>().resendOtp(
                                  context,
                                ),
                          child: Text(
                            provider.isTimerActive
                                ? '00:${provider.timerSeconds.toString().padLeft(2, '0')}'
                                : 'Resend OTP',
                            style: TextStyle(
                              color: provider.isTimerActive
                                  ? AppColors.textPrimary
                                  : AppColors.primaryRed,
                              fontWeight: FontWeight.bold,
                              fontSize: width * 0.035,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: height * 0.04),

                    // 5️⃣ Verify Button
                    CustomPrimaryButton(
                      text: 'Verify & Continue',
                      isLoading: provider.isLoading,
                      onTap: () => context
                          .read<VerifyOtpProvider>()
                          .verifyAndContinue(context),
                    ),

                    SizedBox(height: height * 0.02),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
