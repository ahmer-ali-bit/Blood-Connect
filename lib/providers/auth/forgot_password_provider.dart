import 'package:flutter/material.dart';
import 'package:blood_connect/services/auth_services.dart'; // 👈 AuthService import karein
import 'package:blood_connect/utils/app_validator.dart';

class ForgotPasswordProvider extends ChangeNotifier {
  final TextEditingController emailOrPhoneController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // 🟢 REAL FIREBASE PASSWORD RESET LINK
  Future<void> sendResetLink(BuildContext context) async {
    final bool isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    _isLoading = true;
    notifyListeners();

    try {
      final email = emailOrPhoneController.text.trim();

      // 🟢 Real Firebase Call (Sends email to user's real inbox)
      await AuthServices.sendPasswordResetEmail(email);

      if (!context.mounted) return;

      _showSnackBar(
        context,
        'Password reset link sent to $email! Check your inbox/spam.',
        Colors.green,
      );

      emailOrPhoneController.clear();
    } catch (e) {
      if (!context.mounted) return;
      _showSnackBar(
        context,
        e.toString(), // 👈 Shows Firebase error if email doesn't exist
        Colors.red,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String? validateEmailOrPhone(String? value) =>
      AppValidators.validateDetailedEmailOrPhone(value);

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  void dispose() {
    emailOrPhoneController.dispose();
    super.dispose();
  }
}
