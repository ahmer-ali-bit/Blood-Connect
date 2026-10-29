import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/auth/verify_otp_provider.dart';
import 'package:blood_connect/screens/auth/sign_up.dart';
import 'package:blood_connect/screens/main%20wrapper/main_wrapper.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/widgets/custom_primary_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class VerifyOtpScreen extends StatelessWidget {
  final String userName;
  final String userEmail;

  const VerifyOtpScreen({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          VerifyOtpProvider(pendingName: userName, pendingEmail: userEmail),
      child: const _VerifyOtpView(),
    );
  }
}

class _VerifyOtpView extends StatelessWidget {
  const _VerifyOtpView();

  // 🔙 Back navigation → Delete unverified user + Go to SignUp
  Future<void> _handleBackNavigation(BuildContext context) async {
    // Show confirmation dialog
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Verification?'),
        content: const Text(
          'Your account is not verified yet. If you go back now, your registration will be cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay Here'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Cancel & Go Back'),
          ),
        ],
      ),
    );

    if (shouldExit != true) return;

    if (!context.mounted) return;

    // Delete unverified user from Firebase Auth
    await context.read<VerifyOtpProvider>().cancelAndCleanup();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SignUpScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.watch<VerifyOtpProvider>();

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) _handleBackNavigation(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundOffWhite,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: height * 0.015),

                  // ── Header with Custom Back Button ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => _handleBackNavigation(context),
                        child: Container(
                          padding: EdgeInsets.all(width * 0.025),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundWhite,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.borderGrey),
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: AppColors.textPrimary,
                            size: width * 0.045,
                          ),
                        ),
                      ),
                      Text(
                        'Verify Email',
                        style: TextStyle(
                          fontSize: width * 0.05,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                      SizedBox(width: width * 0.1),
                    ],
                  ),

                  SizedBox(height: height * 0.035),

                  // ── Top Image (forgot_password.png) ──
                  SizedBox(
                    height: height * 0.18,
                    width: width * 0.4,
                    child: Image.asset(
                      'assets/images/forgot_password.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.mark_email_read_rounded,
                        color: AppColors.primaryRed,
                        size: width * 0.25,
                      ),
                    ),
                  ),

                  SizedBox(height: height * 0.025),

                  // ── Title ──
                  Text(
                    'Check Your Email',
                    style: TextStyle(
                      fontSize: width * 0.058,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  SizedBox(height: height * 0.012),

                  // ── Email Address ──
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: width * 0.033,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(
                          text: 'We have sent a verification link to\n',
                        ),
                        TextSpan(
                          text: provider.userEmail ?? 'your email',
                          style: const TextStyle(
                            color: AppColors.primaryRed,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: height * 0.03),

                  // ── Step-by-Step Guide ──
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(width * 0.04),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundWhite,
                      borderRadius: BorderRadius.circular(width * 0.035),
                      border: Border.all(color: AppColors.borderGrey),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How to Verify:',
                          style: TextStyle(
                            fontSize: width * 0.038,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                        SizedBox(height: height * 0.018),
                        _StepItem(
                          stepNumber: '1',
                          icon: Icons.email_outlined,
                          text: 'Open your Email Inbox (Gmail, Yahoo, etc.)',
                          width: width,
                          height: height,
                        ),
                        SizedBox(height: height * 0.015),
                        _StepItem(
                          stepNumber: '2',
                          icon: Icons.link_rounded,
                          text:
                              'Find email from BloodConnect & tap the verification link',
                          width: width,
                          height: height,
                        ),
                        SizedBox(height: height * 0.015),
                        _StepItem(
                          stepNumber: '3',
                          icon: Icons.touch_app_rounded,
                          text:
                              'Come back to this app & tap "Verify & Continue" below',
                          width: width,
                          height: height,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: height * 0.018),

                  // ── Spam Folder Warning ──
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.035,
                      vertical: height * 0.014,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(width * 0.03),
                      border: Border.all(color: const Color(0xFFFFE082)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: const Color(0xFFF57F17),
                          size: width * 0.05,
                        ),
                        SizedBox(width: width * 0.025),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: width * 0.03,
                                color: const Color(0xFF5D4037),
                                height: 1.4,
                              ),
                              children: const [
                                TextSpan(
                                  text: 'Email not found? ',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                TextSpan(
                                  text:
                                      'Please check your Spam / Junk folder and mark it as "Not Spam".',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: height * 0.035),

                  // ── Verify & Continue Button ──
                  CustomPrimaryButton(
                    text: provider.isLoading
                        ? 'Verifying...'
                        : 'Verify & Continue',
                    isLoading: provider.isLoading,
                    onTap: () async {
                      final isSuccess = await context
                          .read<VerifyOtpProvider>()
                          .verifyAndContinue(context);

                      if (isSuccess && context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MainWrapperScreen(),
                          ),
                          (route) => false,
                        );
                      }
                    },
                  ),

                  SizedBox(height: height * 0.025),

                  // ── Resend Email Row ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        provider.isTimerActive
                            ? 'Resend email in '
                            : "Didn't receive email? ",
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: width * 0.033,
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
                              : 'Resend Email',
                          style: TextStyle(
                            color: provider.isTimerActive
                                ? AppColors.textPrimary
                                : AppColors.primaryRed,
                            fontWeight: FontWeight.bold,
                            fontSize: width * 0.033,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: height * 0.03),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Step Item Helper Widget ──
class _StepItem extends StatelessWidget {
  final String stepNumber;
  final IconData icon;
  final String text;
  final double width;
  final double height;

  const _StepItem({
    required this.stepNumber,
    required this.icon,
    required this.text,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: width * 0.07,
          height: width * 0.07,
          decoration: const BoxDecoration(
            color: AppColors.primaryRed,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              stepNumber,
              style: TextStyle(
                color: Colors.white,
                fontSize: width * 0.033,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        SizedBox(width: width * 0.03),
        Icon(icon, color: AppColors.primaryRed, size: width * 0.05),
        SizedBox(width: width * 0.025),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: height * 0.003),
            child: Text(
              text,
              style: TextStyle(
                fontSize: width * 0.032,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
