import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/auth/verify_otp_provider.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:blood_connect/widgets/custom_primary_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pinput/pinput.dart'; // 👈 Imported pinput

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
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final provider = context.watch<VerifyOtpProvider>();

    // 🎨 OTP Box Design (Pinput Theme)
    final defaultPinTheme = PinTheme(
      width: width * 0.12,
      height: width * 0.14,
      textStyle: const TextStyle(
        fontSize: 22,
        color: AppColors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        border: Border.all(color: AppColors.borderGrey, width: 1.5),
        borderRadius: BorderRadius.circular(12),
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
                  children: const [
                    CustomBackButton(),
                    Text(
                      'Verify OTP',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(width: 40),
                  ],
                ),

                SizedBox(height: height * 0.08),

                // 2️⃣ Title & Subtitle
                const Text(
                  'Enter OTP',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.015),
                RichText(
                  textAlign: TextAlign.center,
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                    children: [
                      TextSpan(text: 'We have sent a 6-digit code to\n'),
                      TextSpan(
                        text: '+92 312 345678', // Dynamic data aayega baad me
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
                  length: 6, // 6 boxes as per design
                  defaultPinTheme: defaultPinTheme,
                  focusedPinTheme: focusedPinTheme,
                  submittedPinTheme: submittedPinTheme,
                  showCursor: true,
                  cursor: Container(
                    width: 2,
                    height: 24,
                    color: AppColors.primaryRed,
                  ),
                  onChanged: provider.setOtp,
                  onCompleted: (pin) {
                    // Auto-verify jab 6 digits pure ho jayein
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
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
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
                          fontSize: 14,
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
    );
  }
}
