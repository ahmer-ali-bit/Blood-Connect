import 'dart:async';

import 'package:blood_connect/services/donation_services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class DonationHistoryProvider extends ChangeNotifier {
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
        // Only replace with empty after the first successful load to avoid
        // a flash-of-empty-list while the stream reconnects.
        _donations = list;
        _isLoading = false;
        _error = null;
        _hasLoadedOnce = true;
        notifyListeners();
      },
      onError: (e, st) {
        debugPrint('DonationHistory stream error: $e');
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
