import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/auth/sign_up_provider.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:blood_connect/widgets/custom_primary_button.dart';
import 'package:blood_connect/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SignUpProvider(),
      child: const _SignUpView(),
    );
  }
}

class _SignUpView extends StatelessWidget {
  const _SignUpView();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;

    final provider = context.watch<SignUpProvider>();

    return Scaffold(
      backgroundColor: AppColors.backgroundOffWhite,
      body: SafeArea(
        // 🟢 Center hata diya — content TOP se start
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: Responsive.maxContentWidth,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.04,
                vertical: height * 0.01, // chhoti top padding
              ),
              child: Form(
                key: provider.formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start, // top
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const CustomBackButton(),
                        Text(
                          'Sign Up',
                          style: TextStyle(
                            fontSize: width * 0.055,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: width * 0.1),
                      ],
                    ),

                    SizedBox(height: height * 0.025),

                    Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: width * 0.052,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Join us and save lives',
                      style: TextStyle(
                        fontSize: width * 0.035,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    SizedBox(height: height * 0.025),

                    // Full Name
                    CustomTextField(
                      controller: provider.nameController,
                      hintText: 'Full Name',
                      prefixIcon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.next,
                      validator: provider.validateName,
                    ),
                    SizedBox(height: height * 0.02),

                    // Email
                    CustomTextField(
                      controller: provider.emailController,
                      hintText: 'Email',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: provider.validateEmailOrPhone,
                    ),
                    SizedBox(height: height * 0.02),

                    // Password
                    CustomTextField(
                      controller: provider.passwordController,
                      hintText: 'Password',
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: true,
                      textInputAction: TextInputAction.next,
                      validator: provider.validatePassword,
                    ),
                    SizedBox(height: height * 0.02),

                    // Confirm Password
                    CustomTextField(
                      controller: provider.confirmPasswordController,
                      hintText: 'Confirm Password',
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      validator: provider.validateConfirmPassword,
                    ),

                    SizedBox(height: height * 0.015),

                    // Terms
                    Row(
                      children: [
                        SizedBox(
                          height: width * 0.06,
                          width: width * 0.06,
                          child: Checkbox(
                            value: provider.isTermsAgreed,
                            activeColor: AppColors.primaryRed,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(width * 0.01),
                            ),
                            onChanged: provider.toggleTerms,
                          ),
                        ),
                        SizedBox(width: width * 0.02),
                        Expanded(
                          child: Wrap(
                            children: [
                              Text(
                                'I agree to the ',
                                style: TextStyle(
                                  fontSize: width * 0.033,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  // Open Terms screen
                                },
                                child: Text(
                                  'Terms & Conditions',
                                  style: TextStyle(
                                    fontSize: width * 0.033,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryRed,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: height * 0.025),

                    CustomPrimaryButton(
                      text: provider.isLoading
                          ? 'Please wait...'
                          : 'Create Account',
                      onTap: provider.isLoading
                          ? null
                          : () =>
                                context.read<SignUpProvider>().signUp(context),
                    ),

                    if (provider.isLoading) ...[
                      SizedBox(height: height * 0.02),
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryRed,
                        ),
                      ),
                    ],

                    SizedBox(height: height * 0.02),

                    // Already have account — Wrap = overflow safe
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Already have an account?',
                          style: TextStyle(
                            color: AppColors.normalText,
                            fontSize: width * 0.035,
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Login',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryRed,
                              fontSize: width * 0.035,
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
      ),
    );
  }
}
