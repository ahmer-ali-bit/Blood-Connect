import 'dart:async';
import 'package:flutter/material.dart';

class VerifyOtpProvider extends ChangeNotifier {
  String otpCode = "";
  bool _isLoading = false;

  // Timer State
  int _timerSeconds = 45;
  Timer? _timer;
  bool get isTimerActive => _timerSeconds > 0;

  bool get isLoading => _isLoading;
  int get timerSeconds => _timerSeconds;

  VerifyOtpProvider() {
    _startTimer();
  }

  // ⏱ Start Countdown Timer
  void _startTimer() {
    _timerSeconds = 60;
    notifyListeners();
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

  // 🔄 Resend OTP Action
  Future<void> resendOtp(BuildContext context) async {
    if (isTimerActive) return;

    _showSnackBar(context, 'New OTP sent to your email/phone.', Colors.green);
    _startTimer(); // Restart Timer
  }

  // 📥 Update OTP from Pinput
  void setOtp(String code) {
    otpCode = code;
    notifyListeners();
  }

  // ✅ Verify OTP Action
  Future<void> verifyAndContinue(BuildContext context) async {
    if (otpCode.length < 6) {
      _showSnackBar(context, 'Please enter a complete 6-digit OTP', Colors.red);
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      // TODO: Firebase / API OTP Verification call
      await Future.delayed(const Duration(seconds: 2)); // Mock delay

      if (!context.mounted) return;
      _showSnackBar(context, 'OTP Verified Successfully!', Colors.green);

      // TODO: Navigate to Reset Password or Home Screen
      // Navigator.pushReplacement(...);
    } catch (e) {
      if (!context.mounted) return;
      _showSnackBar(context, 'Invalid OTP. Please try again.', Colors.red);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  @override
  void dispose() {
    _timer?.cancel(); // Memory leak prevent karne ke liye timer cancel
    super.dispose();
  }
}
