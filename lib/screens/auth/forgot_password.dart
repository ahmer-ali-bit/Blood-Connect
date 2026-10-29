import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/auth/forgot_password_provider.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:blood_connect/widgets/custom_primary_button.dart';
import 'package:blood_connect/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ForgotPasswordProvider(),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatelessWidget {
  const _ForgotPasswordView();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;

    final provider = context.watch<ForgotPasswordProvider>();

    return Scaffold(
      backgroundColor: AppColors.backgroundOffWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.05),
            child: Form(
              key: provider.formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CustomBackButton(),
                      Text(
                        'Forgot Password',
                        style: TextStyle(
                          fontSize: width * 0.05,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                      SizedBox(width: width * 0.1),
                    ],
                  ),

                  SizedBox(height: height * 0.04),

                  SizedBox(
                    height: height * 0.22,
                    child: Image.asset(
                      'assets/images/forgot_password.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.mark_email_unread_outlined,
                          size: height * 0.15,
                          color: AppColors.primaryRed,
                        );
                      },
                    ),
                  ),

                  SizedBox(height: height * 0.03),

                  Text(
                    'Forgot Password?',
                    style: TextStyle(
                      fontSize: width * 0.055,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryNavy,
                    ),
                  ),

                  SizedBox(height: height * 0.012),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                    child: Text(
                      'Enter your email or phone number and we’ll send you a link to reset your password.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: width * 0.035,
                        color: AppColors.textSecondary,
                        height: 1.4,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),

                  SizedBox(height: height * 0.04),

                  CustomTextField(
                    controller: provider.emailOrPhoneController,
                    hintText: 'Email',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    validator: provider.validateEmailOrPhone,
                  ),

                  SizedBox(height: height * 0.035),

                  CustomPrimaryButton(
                    text: provider.isLoading
                        ? 'Sending Link...'
                        : 'Send Reset Link',
                    onTap: provider.isLoading
                        ? null
                        : () => context
                              .read<ForgotPasswordProvider>()
                              .sendResetLink(context),
                  ),

                  if (provider.isLoading) ...[
                    SizedBox(height: height * 0.02),
                    const CircularProgressIndicator(
                      color: AppColors.primaryRed,
                    ),
                  ],

                  SizedBox(height: height * 0.1),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Back to ',
                        style: TextStyle(
                          fontSize: width * 0.035,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          'Login',
                          style: TextStyle(
                            fontSize: width * 0.035,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: height * 0.02),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
