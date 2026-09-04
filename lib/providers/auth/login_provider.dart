import 'package:blood_connect/screens/main wrapper/main_wrapper.dart';
import 'package:blood_connect/services/auth_services.dart';
import 'package:blood_connect/utils/app_validator.dart';
import 'package:flutter/material.dart';

class LoginProvider extends ChangeNotifier {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? validateEmailOrPhone(String? value) =>
      AppValidators.validateDetailedEmailOrPhone(value);

  String? validatePassword(String? value) =>
      AppValidators.validateDetailedPassword(value);

  // ✅ Login direct app mein le jayega, koi check nahi karega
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

  // ✅ Google Sign-In bhi direct app mein le jayega
  Future<void> loginWithGoogle(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      final cred = await AuthServices.signInWithGoogle();
      if (cred == null) return;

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
