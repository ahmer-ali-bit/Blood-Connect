import 'dart:async';
import 'package:blood_connect/services/auth_services.dart';
import 'package:blood_connect/services/patient_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum PatientTab { pending, cleared }

class PatientProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _pendingRequests = [];
  List<Map<String, dynamic>> _clearedRequests = [];
  bool _isLoading = true;
  String _userRole = 'user';
  bool _isRoleLoaded = false;
  PatientTab _selectedTab = PatientTab.pending;

  StreamSubscription? _pendingSub;
  StreamSubscription? _clearedSub;
  StreamSubscription? _authSub;

  // Getters
  List<Map<String, dynamic>> get pendingRequests => _pendingRequests;
  List<Map<String, dynamic>> get clearedRequests => _clearedRequests;
  bool get isLoading => _isLoading;
  String get userRole => _userRole;
  bool get isRoleLoaded => _isRoleLoaded;
  bool get canSeeAllRequests => AuthServices.isAdminOrVolunteer(_userRole);
  PatientTab get selectedTab => _selectedTab;

  int get pendingCount => _pendingRequests.length;
  int get clearedCount => _clearedRequests.length;
  int get totalCount => _pendingRequests.length + _clearedRequests.length;

  List<Map<String, dynamic>> get currentTabRequests =>
      _selectedTab == PatientTab.pending ? _pendingRequests : _clearedRequests;

  PatientProvider() {
    _init();
  }

  Future<void> _init() async {
    _userRole = await AuthServices.getCurrentUserRole();
    _isRoleLoaded = true;
    notifyListeners();

    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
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
    _clearedSub?.cancel();

    // Listen to PENDING requests
    final pendingStream = canSeeAllRequests
        ? PatientService.streamAllPatientRequestsByStatus('pending')
        : PatientService.streamMyPatientRequestsByStatus('pending');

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

    // Listen to CLEARED requests
    final clearedStream = canSeeAllRequests
        ? PatientService.streamAllPatientRequestsByStatus('cleared')
        : PatientService.streamMyPatientRequestsByStatus('cleared');

    _clearedSub = clearedStream.listen(
      (list) {
        _clearedRequests = list;
        notifyListeners();
      },
      onError: (e) {
        _clearedRequests = [];
        notifyListeners();
      },
      cancelOnError: false,
    );
  }

  void changeTab(PatientTab tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  // ✅ Admin marks patient as cleared
  Future<void> markAsCleared(BuildContext context, String requestId) async {
    try {
      await PatientService.markAsCleared(requestId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Patient request marked as cleared!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to clear: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ❌ User cancels patient request
  Future<void> cancelPatientRequest(
    BuildContext context,
    String requestId,
  ) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Patient Request?'),
        content: const Text(
          'Are you sure you want to cancel this patient request?',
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
      await PatientService.cancelPatientRequest(requestId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Patient request cancelled successfully.'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to cancel: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void resetOnLogout() {
    _pendingSub?.cancel();
    _clearedSub?.cancel();
    _pendingSub = null;
    _clearedSub = null;
    _pendingRequests = [];
    _clearedRequests = [];
    _isLoading = false;
    _userRole = 'user';
    _isRoleLoaded = false;
    _selectedTab = PatientTab.pending;
    notifyListeners();
  }

  @override
  void dispose() {
    _pendingSub?.cancel();
    _clearedSub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}
