import 'dart:async';
import 'package:blood_connect/services/blood_request.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum RequestTab { all, urgent, nearMe }

class RequestsProvider extends ChangeNotifier {
  RequestTab _selectedTab = RequestTab.all;
  RequestTab get selectedTab => _selectedTab;

  List<Map<String, dynamic>> _myRequests = [];
  bool _isLoading = true;
  String? _error;

  StreamSubscription? _subscription;
  StreamSubscription? _authSubscription;

  List<Map<String, dynamic>> get allRequests => _myRequests;
  bool get isLoading => _isLoading;
  String? get error => _error;

  RequestsProvider() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        resetOnLogout();
      } else {
        _listenMyRequests();
      }
    });
  }

  void _listenMyRequests() {
    if (FirebaseAuth.instance.currentUser == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    _subscription?.cancel();
    _subscription = RequestService.streamMyRequests().listen(
      (list) {
        _myRequests = list;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        // 🟢 Silent catch - never crashes
        _myRequests = [];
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
    _myRequests = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  void retry() => _listenMyRequests();

  List<Map<String, dynamic>> get filteredRequests {
    switch (_selectedTab) {
      case RequestTab.urgent:
        return _myRequests.where((r) => r['isUrgent'] == true).toList();
      case RequestTab.nearMe:
        return List<Map<String, dynamic>>.from(_myRequests);
      case RequestTab.all:
      default:
        return _myRequests;
    }
  }

  void changeTab(RequestTab tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  String formatDistanceOrTime(Map<String, dynamic> req) {
    final loc = req['location']?.toString();
    if (loc != null && loc.isNotEmpty) return loc;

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

  Future<void> cancelRequest(BuildContext context, String requestId) async {
    try {
      await RequestService.cancelRequest(requestId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Request cancelled'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}
