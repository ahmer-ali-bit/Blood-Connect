import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/auth/login_provider.dart';
import 'package:blood_connect/screens/auth/forgot_password.dart';
import 'package:blood_connect/screens/auth/sign_up.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/widgets/custom_primary_button.dart';
import 'package:blood_connect/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginProvider(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatelessWidget {
  const _LoginView();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;

    final provider = context.watch<LoginProvider>();

    return Scaffold(
      backgroundColor: AppColors.backgroundOffWhite,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: Responsive.maxContentWidth,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: width * 0.06),
              child: Form(
                key: provider.formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: height * 0.02),

                    // Header
                    Center(
                      child: Text(
                        'Login',
                        style: TextStyle(
                          fontSize: width * 0.058,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),

                    SizedBox(height: height * 0.02),

                    // Logo
                    SizedBox(
                      height: height * 0.18,
                      width: width * 0.4,
                      child: Image.asset(
                        'assets/images/blood drop.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.water_drop,
                          size: width * 0.25,
                          color: AppColors.primaryRed,
                        ),
                      ),
                    ),

                    SizedBox(height: height * 0.02),

                    // Welcome Back
                    Center(
                      child: Text(
                        'Welcome Back',
                        style: TextStyle(
                          fontSize: width * 0.052,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),

                    SizedBox(height: height * 0.005),

                    Center(
                      child: Text(
                        'Login to continue',
                        style: TextStyle(
                          fontSize: width * 0.035,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    SizedBox(height: height * 0.035),

                    // Email
                    CustomTextField(
                      controller: provider.emailController,
                      hintText: 'Email or Phone Number',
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
                      textInputAction: TextInputAction.done,
                      validator: provider.validatePassword,
                    ),

                    // Forgot Password
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ForgotPasswordScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Forgot Password?',
                          style: TextStyle(
                            fontSize: width * 0.037,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryRed,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: height * 0.008),

                    // Login Button
                    CustomPrimaryButton(
                      text: provider.isLoading ? 'Logging in...' : 'Login',
                      onTap: provider.isLoading
                          ? null
                          : () => context.read<LoginProvider>().login(context),
                    ),

                    if (provider.isLoading) ...[
                      SizedBox(height: height * 0.02),
                      const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryRed,
                        ),
                      ),
                    ],

                    SizedBox(height: height * 0.03),

                    // Divider
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(
                            thickness: 1.5,
                            color: Color.fromARGB(255, 209, 201, 201),
                          ),
                        ),

                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: width * 0.02,
                          ),
                          child: Text(
                            'or continue with',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: width * 0.033,
                            ),
                          ),
                        ),

                        const Expanded(
                          child: Divider(
                            thickness: 1.5,
                            color: Color.fromARGB(255, 209, 201, 201),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: height * 0.025),

                    // Social buttons
                    Row(
                      children: [
                        Expanded(
                          child: _SocialButton(
                            iconPath: 'assets/images/google.png',
                            label: 'Google',
                            onTap: () => context
                                .read<LoginProvider>()
                                .loginWithGoogle(context),
                          ),
                        ),

                        SizedBox(width: width * 0.03),

                        Expanded(
                          child: _SocialButton(
                            iconPath: 'assets/images/facebook.png',
                            label: 'Facebook',
                            onTap: () => context
                                .read<LoginProvider>()
                                .loginWithFacebook(context),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: height * 0.03),

                    // Create Account
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          "Don't have an account?",
                          style: TextStyle(
                            color: AppColors.normalText,
                            fontSize: width * 0.037,
                          ),
                        ),

                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SignUpScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'Create Account',
                            style: TextStyle(
                              fontSize: width * 0.037,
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
      ),
    );
  }
}

/// Responsive Social Button
class _SocialButton extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback onTap;

  const _SocialButton({
    required this.iconPath,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height * 0.058,
        decoration: BoxDecoration(
          color: AppColors.borderGrey.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(width * 0.03),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: Colors.transparent,
              radius: width * 0.025,
              child: Image.asset(
                iconPath,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    Icon(Icons.g_mobiledata, size: width * 0.04),
              ),
            ),

            SizedBox(width: width * 0.025),

            Center(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: width * 0.035,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
