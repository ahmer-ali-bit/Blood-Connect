import 'package:blood_connect/screens/auth/verify_otp_screen.dart';
import 'package:blood_connect/services/auth_services.dart';
import 'package:blood_connect/utils/app_validator.dart';
import 'package:flutter/material.dart';

class SignUpProvider extends ChangeNotifier {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  String? validateName(String? v) => AppValidators.validateName(v);

  String? validateEmailOrPhone(String? v) =>
      AppValidators.validateDetailedEmailOrPhone(v);

  String? validatePassword(String? v) =>
      AppValidators.validateDetailedPassword(v);

  String? validateConfirmPassword(String? v) =>
      AppValidators.validateConfirmPassword(v, passwordController.text);

  Future<void> signUp(BuildContext context) async {
    final bool isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    _isLoading = true;
    notifyListeners();

    try {
      final name = nameController.text.trim();
      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      // ✅ STEP 1: Firebase Auth mein user create karo (Firestore mein NAHI)
      await AuthServices.createAuthUserOnly(
        email: email,
        password: password,
        name: name,
      );

      // ✅ STEP 2: Verification email bhejo
      try {
        await AuthServices.sendVerificationEmail();
      } catch (e) {
        debugPrint('Verification email send failed: $e');
      }

      if (!context.mounted) return;

      _showSnackBar(
        context,
        'Verification email sent! Please check your inbox.',
        Colors.green,
      );

      // ✅ STEP 3: OTP screen par redirect karo along with user data
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => VerifyOtpScreen(userName: name, userEmail: email),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      final String message = e
          .toString()
          .replaceAll('Exception: ', '')
          .replaceAll('PlatformException', '')
          .trim();

      _showSnackBar(
        context,
        message.isEmpty
            ? 'An account already exists with this email address.'
            : message,
        Colors.red,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
