import 'dart:async';
import 'package:blood_connect/services/auth_services.dart';
import 'package:blood_connect/services/blood_request.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum RequestTab { pending, donated }

class RequestsProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _pendingRequests = [];
  List<Map<String, dynamic>> _donatedRequests = [];
  bool _isLoading = true;
  String _userRole = 'user';
  bool _isRoleLoaded = false;
  RequestTab _selectedTab = RequestTab.pending;

  StreamSubscription? _pendingSub;
  StreamSubscription? _donatedSub;
  StreamSubscription? _authSubscription;

  // ✅ Getters
  List<Map<String, dynamic>> get pendingRequests => _pendingRequests;
  List<Map<String, dynamic>> get donatedRequests => _donatedRequests;
  bool get isLoading => _isLoading;
  String get userRole => _userRole;
  bool get isRoleLoaded => _isRoleLoaded;
  bool get canSeeAllRequests => AuthServices.isAdminOrVolunteer(_userRole);
  RequestTab get selectedTab => _selectedTab;

  int get pendingCount => _pendingRequests.length;
  int get donatedCount => _donatedRequests.length;
  int get totalCount => _pendingRequests.length + _donatedRequests.length;

  List<Map<String, dynamic>> get currentTabRequests =>
      _selectedTab == RequestTab.pending ? _pendingRequests : _donatedRequests;

  RequestsProvider() {
    _init();
  }

  Future<void> _init() async {
    _userRole = await AuthServices.getCurrentUserRole();
    _isRoleLoaded = true;
    notifyListeners();

    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        resetOnLogout();
      } else {
        _loadRoleAndListen();
      }
    });

    if (FirebaseAuth.instance.currentUser != null) {
      _loadRoleAndListen();
    }
  }

  Future<void> _loadRoleAndListen() async {
    _userRole = await AuthServices.getCurrentUserRole();
    _isRoleLoaded = true;
    notifyListeners();

    _isLoading = true;
    notifyListeners();

    _pendingSub?.cancel();
    _donatedSub?.cancel();

    // 1. Pending Stream (Normal user ke liye apni, Admin ke liye All)
    final pendingStream = canSeeAllRequests
        ? RequestService.streamAllRequestsByStatus('pending')
        : RequestService.streamMyRequestsByStatus('pending');

    _pendingSub = pendingStream.listen(
      (list) {
        _pendingRequests = list;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _pendingRequests = [];
        _isLoading = false;
        notifyListeners();
      },
      cancelOnError: false,
    );

    // 2. Donated Stream
    final donatedStream = canSeeAllRequests
        ? RequestService.streamAllRequestsByStatus('donated')
        : RequestService.streamMyRequestsByStatus('donated');

    _donatedSub = donatedStream.listen(
      (list) {
        _donatedRequests = list;
        notifyListeners();
      },
      onError: (e) {
        _donatedRequests = [];
        notifyListeners();
      },
      cancelOnError: false,
    );
  }

  void changeTab(RequestTab tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  // ✅ Mark Request as Donated (Admin Action)
  Future<void> markAsDonated(BuildContext context, String requestId) async {
    try {
      await RequestService.markAsDonated(requestId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request marked as donated! History updated.'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ❌ Cancel Request
  Future<void> cancelRequest(BuildContext context, String requestId) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Request?'),
        content: const Text(
          'Are you sure you want to cancel this blood request?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (shouldCancel != true) return;

    try {
      await RequestService.cancelRequest(requestId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Blood request cancelled successfully.'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to cancel request: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void resetOnLogout() {
    _pendingSub?.cancel();
    _donatedSub?.cancel();
    _pendingSub = null;
    _donatedSub = null;
    _pendingRequests = [];
    _donatedRequests = [];
    _isLoading = false;
    _userRole = 'user';
    _isRoleLoaded = false;
    _selectedTab = RequestTab.pending;
    notifyListeners();
  }

  @override
  void dispose() {
    _pendingSub?.cancel();
    _donatedSub?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}
