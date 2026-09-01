import 'dart:async';
import 'package:blood_connect/services/blood_request.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum OthersRequestTab { all, urgent, normal }

class OthersRequestsProvider extends ChangeNotifier {
  OthersRequestTab _selectedTab = OthersRequestTab.all;
  OthersRequestTab get selectedTab => _selectedTab;

  List<Map<String, dynamic>> _othersRequests = [];
  bool _isLoading = true;
  String? _error;

  StreamSubscription? _subscription;
  StreamSubscription? _authSubscription;

  List<Map<String, dynamic>> get othersRequests => _othersRequests;
  bool get isLoading => _isLoading;
  String? get error => _error;

  OthersRequestsProvider() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        resetOnLogout();
      } else {
        _listen();
      }
    });
  }

  void _listen() {
    if (FirebaseAuth.instance.currentUser == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    _subscription?.cancel();
    _subscription = RequestService.streamOthersRequests().listen(
      (list) {
        _othersRequests = list;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _othersRequests = [];
        _isLoading = false;
        notifyListeners();
      },
      cancelOnError: false,
    );
  }

  // 🟢 LOGOUT-SAFE RESET METHOD
  void resetOnLogout() {
    _subscription?.cancel();
    _subscription = null;
    _othersRequests = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  void retry() => _listen();

  List<Map<String, dynamic>> get filteredRequests {
    switch (_selectedTab) {
      case OthersRequestTab.urgent:
        return _othersRequests.where((r) => r['isUrgent'] == true).toList();
      case OthersRequestTab.normal:
        return _othersRequests.where((r) => r['isUrgent'] != true).toList();
      case OthersRequestTab.all:
      default:
        return _othersRequests;
    }
  }

  List<Map<String, dynamic>> get urgentPreview {
    return _othersRequests.where((r) => r['isUrgent'] == true).take(3).toList();
  }

  void changeTab(OthersRequestTab tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  String formatSubtitle(Map<String, dynamic> req) {
    final loc = req['location']?.toString();
    if (loc != null && loc.isNotEmpty) return loc;

    final name = req['requesterName']?.toString();
    if (name != null && name.isNotEmpty) return 'By $name';

    final created = req['createdAt'];
    if (created is Timestamp) {
      final d = created.toDate();
      final diff = DateTime.now().difference(d);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    }
    return 'Recently';
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}
