import 'package:blood_connect/screens/main%20wrapper/main_wrapper.dart';
import 'package:blood_connect/services/auth_services.dart';
import 'package:blood_connect/utils/app_validator.dart';
import 'package:flutter/material.dart';

class LoginProvider extends ChangeNotifier {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // 🟢 1. FIXED: Added validateEmailOrPhone getter
  String? validateEmailOrPhone(String? value) =>
      AppValidators.validateDetailedEmailOrPhone(value);

  // 🟢 2. Password Validator
  String? validatePassword(String? value) =>
      AppValidators.validateDetailedPassword(value);

  // 🟢 3. EMAIL & PASSWORD LOGIN
  Future<void> login(BuildContext context) async {
    final bool isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    _isLoading = true;
    notifyListeners();

    try {
      await AuthServices.login(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (!context.mounted) return;

      _showSnackBar(context, 'Login successful! Welcome back.', Colors.green);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainWrapperScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;
      _showSnackBar(
        context,
        e.toString().replaceAll('Exception: ', '').trim(),
        Colors.red,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🟢 4. GOOGLE SIGN-IN
  Future<void> loginWithGoogle(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      final cred = await AuthServices.signInWithGoogle();
      if (cred == null) return; // User cancelled

      if (!context.mounted) return;
      _showSnackBar(context, 'Signed in with Google!', Colors.green);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainWrapperScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;
      _showSnackBar(
        context,
        e.toString().replaceAll('Exception: ', '').trim(),
        Colors.red,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🟢 5. FIXED: Added loginWithFacebook (Placeholder)
  Future<void> loginWithFacebook(BuildContext context) async {
    _showSnackBar(context, 'Facebook Sign-In coming soon!', Colors.orange);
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
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
