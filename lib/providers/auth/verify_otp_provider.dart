import 'dart:async';
import 'package:blood_connect/services/auth_services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class VerifyOtpProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _userEmail;

  // Pending user data (temporary storage before Firestore save)
  final String pendingName;
  final String pendingEmail;

  int _timerSeconds = 45;
  Timer? _timer;
  bool get isTimerActive => _timerSeconds > 0;

  bool get isLoading => _isLoading;
  int get timerSeconds => _timerSeconds;
  String? get userEmail => _userEmail;

  VerifyOtpProvider({required this.pendingName, required this.pendingEmail}) {
    _userEmail = pendingEmail;
    _startTimer();
  }

  void _startTimer() {
    _timerSeconds = 60;
    notifyListeners();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSeconds > 0) {
        _timerSeconds--;
        notifyListeners();
      } else {
        _timer?.cancel();
        notifyListeners();
      }
    });
  }

  // ✅ VERIFY & SAVE PROFILE TO FIRESTORE
  Future<bool> verifyAndContinue(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (context.mounted) {
          _showSnackBar(
            context,
            'Session expired. Please sign up again.',
            Colors.red,
          );
        }
        return false;
      }

      // Firebase se latest verification status fetch karo
      await user.reload();
      final refreshedUser = FirebaseAuth.instance.currentUser;

      if (refreshedUser != null && refreshedUser.emailVerified) {
        // ✅ Email verified — Ab Firestore mein profile save karo
        try {
          await AuthServices.saveUserProfileToFirestore(
            name: pendingName,
            email: pendingEmail,
          );

          if (context.mounted) {
            _showSnackBar(
              context,
              'Email verified! Account created successfully.',
              Colors.green,
            );
          }
          return true;
        } catch (e) {
          if (context.mounted) {
            _showSnackBar(
              context,
              'Verified but failed to save profile. Please contact support.',
              Colors.red,
            );
          }
          return false;
        }
      } else {
        if (context.mounted) {
          _showSnackBar(
            context,
            'Email not verified yet. Please click the link in your email first.',
            Colors.orange,
          );
        }
        return false;
      }
    } catch (e) {
      if (context.mounted) {
        _showSnackBar(
          context,
          'Verification failed. Please try again.',
          Colors.red,
        );
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🔁 RESEND VERIFICATION EMAIL
  Future<void> resendOtp(BuildContext context) async {
    if (isTimerActive) return;

    _isLoading = true;
    notifyListeners();

    try {
      await AuthServices.sendVerificationEmail();

      if (!context.mounted) return;
      _showSnackBar(
        context,
        'Verification email resent! Check your inbox.',
        Colors.green,
      );
      _startTimer();
    } catch (e) {
      if (!context.mounted) return;
      _showSnackBar(context, 'Failed to resend email: $e', Colors.red);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🗑️ CANCEL & CLEANUP (Back button ya cancel dabane par)
  Future<void> cancelAndCleanup() async {
    try {
      await AuthServices.deleteUnverifiedUser();
    } catch (e) {
      debugPrint('Cleanup error: $e');
    }
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
