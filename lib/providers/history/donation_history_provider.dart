import 'dart:async';

import 'package:blood_connect/services/donation_services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class DonationHistoryProvider extends ChangeNotifier {
  /// Jis user ki history dikhani hai (self ya dusra donor)
  final String targetUserId;

  List<Map<String, dynamic>> _donations = [];
  bool _isLoading = true;
  String? _error;
  bool _hasLoadedOnce = false;

  StreamSubscription? _sub;

  DonationHistoryProvider({required this.targetUserId}) {
    _listen();
  }

  List<Map<String, dynamic>> get donations => _donations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _listen() {
    final uid = targetUserId.trim();

    if (uid.isEmpty) {
      debugPrint('DonationHistory: empty targetUserId');
      _donations = [];
      _isLoading = false;
      _error = 'User not found';
      notifyListeners();
      return;
    }

    if (FirebaseAuth.instance.currentUser == null) {
      _donations = [];
      _isLoading = false;
      _error = 'Please login';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    _sub?.cancel();
    _sub = DonationService.streamDonationsByUser(uid).listen(
      (list) {
        // 🟢 Data aaye to rakho — empty se pehle wali list mat mitao blindly
        // (sirf pehli load ke baad empty valid hai)
        _donations = list;
        _isLoading = false;
        _error = null;
        _hasLoadedOnce = true;
        notifyListeners();
      },
      onError: (e, st) {
        debugPrint('DonationHistory stream error: $e');
        // 🟢 Agar pehle data aa chuka tha, clear mat karo (flash empty fix)
        if (!_hasLoadedOnce) {
          _donations = [];
        }
        _isLoading = false;
        _error = e.toString().contains('permission')
            ? 'Permission denied. Update Firestore rules for donations read.'
            : null;
        notifyListeners();
      },
      cancelOnError: false,
    );
  }

  void retry() {
    _hasLoadedOnce = false;
    _listen();
  }

  void resetOnLogout() {
    _sub?.cancel();
    _sub = null;
    _donations = [];
    _isLoading = false;
    _error = null;
    _hasLoadedOnce = false;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
