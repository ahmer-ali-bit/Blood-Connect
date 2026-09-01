import 'package:blood_connect/screens/main%20wrapper/main_wrapper.dart';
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

  bool _isTermsAgreed = false;
  bool _isLoading = false;

  bool get isTermsAgreed => _isTermsAgreed;
  bool get isLoading => _isLoading;

  void toggleTerms(bool? value) {
    _isTermsAgreed = value ?? false;
    notifyListeners();
  }

  // 🟢 1. VALIDATORS (Screen me error fix karne ke liye)
  String? validateName(String? v) => AppValidators.validateName(v);

  // 🟢 FIXED: validateEmailOrPhone getter added!
  String? validateEmailOrPhone(String? v) =>
      AppValidators.validateDetailedEmailOrPhone(v);

  String? validatePassword(String? v) =>
      AppValidators.validateDetailedPassword(v);

  String? validateConfirmPassword(String? v) =>
      AppValidators.validateConfirmPassword(v, passwordController.text);

  // 🟢 2. REAL FIREBASE SIGN UP
  Future<void> signUp(BuildContext context) async {
    // 1) Terms Check
    if (!_isTermsAgreed) {
      _showSnackBar(
        context,
        'Please accept the Terms & Conditions to proceed',
        Colors.orange,
      );
      formKey.currentState?.validate();
      return;
    }

    // 2) Form Validation Check
    final bool isValid = formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    // 3) Start Loading
    _isLoading = true;
    notifyListeners();

    try {
      await AuthServices.signUp(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (!context.mounted) return;

      _showSnackBar(context, 'Account created successfully!', Colors.green);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainWrapperScreen()),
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
