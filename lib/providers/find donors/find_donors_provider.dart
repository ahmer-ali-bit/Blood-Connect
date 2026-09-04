import 'dart:async';
import 'package:blood_connect/services/auth_services.dart';
import 'package:blood_connect/services/donor_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum DonorTab { pending, donated }

class DonorsProvider extends ChangeNotifier {
  String _selectedBloodGroup = 'All';
  String _searchQuery = '';
  String _userRole = 'user';
  bool _isRoleLoaded = false;
  DonorTab _selectedTab = DonorTab.pending;

  final PageController pageController = PageController(initialPage: 0);
  int _innerPageIndex = 0;
  Map<String, String>? _selectedDonor;
  bool _openedFromCard = false;

  // ✅ Separate lists for pending & donated
  List<Map<String, String>> _pendingDonors = [];
  List<Map<String, String>> _donatedDonors = [];
  List<Map<String, dynamic>> _donorSummary = [];

  bool _isLoading = true;
  String? _error;

  StreamSubscription? _pendingSub;
  StreamSubscription? _donatedSub;
  StreamSubscription? _summarySubscription;
  StreamSubscription? _authSubscription;

  // Getters
  String get selectedBloodGroup => _selectedBloodGroup;
  String get searchQuery => _searchQuery;
  String get userRole => _userRole;
  bool get isRoleLoaded => _isRoleLoaded;
  int get innerPageIndex => _innerPageIndex;
  Map<String, String>? get selectedDonor => _selectedDonor;
  bool get showBackButton => _openedFromCard && _innerPageIndex == 1;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DonorTab get selectedTab => _selectedTab;

  bool get canSeeFullDetails => AuthServices.isAdminOrVolunteer(_userRole);

  // ✅ Tab counts
  int get pendingCount => _pendingDonors.length;
  int get donatedCount => _donatedDonors.length;
  int get totalCount => _pendingDonors.length + _donatedDonors.length;

  final List<String> bloodGroups = const [
    'All',
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  DonorsProvider() {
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

    if (canSeeFullDetails) {
      _listenToBothStatuses();
    } else {
      _listenToSummary();
    }
  }

  // ✅ Admin: Listen to both pending & donated
  void _listenToBothStatuses() {
    _cancelSubscriptions();
    _isLoading = true;
    notifyListeners();

    // Pending stream
    _pendingSub = DonorService.streamDonorsByStatus('pending').listen(
      (list) {
        _pendingDonors = list;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _pendingDonors = [];
        _isLoading = false;
        notifyListeners();
      },
      cancelOnError: false,
    );

    // Donated stream
    _donatedSub = DonorService.streamDonorsByStatus('donated').listen(
      (list) {
        _donatedDonors = list;
        notifyListeners();
      },
      onError: (e) {
        _donatedDonors = [];
        notifyListeners();
      },
      cancelOnError: false,
    );
  }

  // ✅ Normal user: Summary only
  void _listenToSummary() {
    _cancelSubscriptions();
    _isLoading = true;
    notifyListeners();

    _summarySubscription = DonorService.streamDonorSummary().listen(
      (summaryList) {
        _donorSummary = summaryList;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _donorSummary = [];
        _isLoading = false;
        notifyListeners();
      },
      cancelOnError: false,
    );
  }

  void _cancelSubscriptions() {
    _pendingSub?.cancel();
    _pendingSub = null;
    _donatedSub?.cancel();
    _donatedSub = null;
    _summarySubscription?.cancel();
    _summarySubscription = null;
  }

  void resetOnLogout() {
    _cancelSubscriptions();
    _pendingDonors = [];
    _donatedDonors = [];
    _donorSummary = [];
    _isLoading = false;
    _error = null;
    _userRole = 'user';
    _isRoleLoaded = false;
    _selectedTab = DonorTab.pending;
    notifyListeners();
  }

  // ✅ Change tab
  void changeTab(DonorTab tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  // ✅ Mark as Donated
  Future<void> markAsDonated(BuildContext context, String requestId) async {
    if (requestId.isEmpty) return;

    try {
      await DonorService.markAsDonated(requestId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request marked as donated successfully!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // ✅ Current tab's filtered donors list
  List<Map<String, String>> get donors {
    final currentList = _selectedTab == DonorTab.pending
        ? _pendingDonors
        : _donatedDonors;

    final query = _searchQuery.trim().toLowerCase();
    var filtered = currentList;

    if (_selectedBloodGroup != 'All') {
      filtered = filtered
          .where((d) => d['requestBloodGroup'] == _selectedBloodGroup)
          .toList();
    }

    if (query.isNotEmpty) {
      final matchedGroup = _matchBloodGroupFromQuery(query);

      filtered = filtered.where((donor) {
        final name = (donor['name'] ?? '').toLowerCase();
        final bg = (donor['requestBloodGroup'] ?? '').toLowerCase();
        final loc = (donor['requestLocation'] ?? '').toLowerCase();
        final phone = (donor['requestContactPhone'] ?? '').toLowerCase();

        if (matchedGroup != null) {
          return donor['requestBloodGroup'] == matchedGroup;
        }

        return name.contains(query) ||
            bg.contains(query) ||
            loc.contains(query) ||
            phone.contains(query);
      }).toList();
    }

    return filtered;
  }

  String? _matchBloodGroupFromQuery(String query) {
    final cleaned = query
        .replaceAll(' ', '')
        .replaceAll('plus', '+')
        .replaceAll('positive', '+')
        .replaceAll('minus', '-')
        .replaceAll('negative', '-');

    for (final group in bloodGroups) {
      if (group.toLowerCase() == cleaned) return group;
    }

    final looksLikeBloodGroup =
        cleaned.contains('+') ||
        cleaned.contains('-') ||
        cleaned == 'a' ||
        cleaned == 'b' ||
        cleaned == 'o' ||
        cleaned == 'ab';

    if (!looksLikeBloodGroup) return null;

    final sorted = [...bloodGroups]
      ..sort((a, b) => b.length.compareTo(a.length));

    for (final group in sorted) {
      final g = group.toLowerCase();
      if (g.startsWith(cleaned) || g.contains(cleaned)) return group;
    }
    return null;
  }

  List<Map<String, dynamic>> get donorSummary {
    if (_selectedBloodGroup == 'All') {
      return _donorSummary;
    }
    return _donorSummary
        .where(
          (s) => s['bloodGroup'] == _selectedBloodGroup || s['isTotal'] == true,
        )
        .toList();
  }

  int get totalAvailableDonors {
    if (_donorSummary.isNotEmpty) {
      final totalEntry = _donorSummary.firstWhere(
        (s) => s['isTotal'] == true,
        orElse: () => {'count': 0},
      );
      return totalEntry['count'] ?? 0;
    }
    return _pendingDonors.length;
  }

  void selectBloodGroup(String group) {
    _selectedBloodGroup = group;
    notifyListeners();
  }

  void updateSearch(String value) {
    _searchQuery = value;
    final matched = _matchBloodGroupFromQuery(value.trim().toLowerCase());
    if (matched != null) {
      _selectedBloodGroup = matched;
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _selectedBloodGroup = 'All';
    notifyListeners();
  }

  void openDonorProfile(Map<String, String> donor) {
    _selectedDonor = donor;
    _openedFromCard = true;
    _innerPageIndex = 1;
    notifyListeners();

    pageController.animateToPage(
      1,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  void closeDonorProfile() {
    _openedFromCard = false;
    _innerPageIndex = 0;
    notifyListeners();

    pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );

    Future.delayed(const Duration(milliseconds: 300), () {
      _selectedDonor = null;
      notifyListeners();
    });
  }

  void onInnerPageChanged(int index) {
    _innerPageIndex = index;
    if (index == 0) {
      _openedFromCard = false;
      _selectedDonor = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    _authSubscription?.cancel();
    pageController.dispose();
    super.dispose();
  }
}
