import 'dart:async';
import 'package:blood_connect/services/donor_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class DonorsProvider extends ChangeNotifier {
  String _selectedBloodGroup = 'O+';
  String _searchQuery = '';

  final PageController pageController = PageController(initialPage: 0);
  int _innerPageIndex = 0;
  Map<String, String>? _selectedDonor;
  bool _openedFromCard = false;

  List<Map<String, String>> _allRealDonors = [];
  bool _isLoading = true;
  String? _error;

  StreamSubscription? _subscription;
  StreamSubscription? _authSubscription;

  String get selectedBloodGroup => _selectedBloodGroup;
  String get searchQuery => _searchQuery;
  int get innerPageIndex => _innerPageIndex;
  Map<String, String>? get selectedDonor => _selectedDonor;
  // Only show back button when navigated from a donor card AND viewing detail page.
  bool get showBackButton => _openedFromCard && _innerPageIndex == 1;
  bool get isLoading => _isLoading;
  String? get error => _error;

  final List<String> bloodGroups = const [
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
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        resetOnLogout();
      } else {
        _listenToRealDonors();
      }
    });
  }

  void _listenToRealDonors() {
    if (FirebaseAuth.instance.currentUser == null) return;

    _isLoading = true;
    notifyListeners();

    _subscription?.cancel();
    _subscription = DonorService.streamDonors().listen(
      (donorsList) {
        _allRealDonors = donorsList;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _allRealDonors = [];
        _isLoading = false;
        notifyListeners();
      },
      cancelOnError: false,
    );
  }

  void resetOnLogout() {
    _subscription?.cancel();
    _subscription = null;
    _allRealDonors = [];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  List<Map<String, String>> get donors {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return _allRealDonors
          .where((donor) => donor['bloodGroup'] == _selectedBloodGroup)
          .toList();
    }

    final matchedGroup = _matchBloodGroupFromQuery(query);

    return _allRealDonors.where((donor) {
      final name = (donor['name'] ?? '').toLowerCase();
      final bloodGroup = donor['bloodGroup'] ?? '';
      final bloodGroupLower = bloodGroup.toLowerCase();
      final distance = (donor['distance'] ?? '').toLowerCase();
      final location = (donor['location'] ?? '').toLowerCase();

      if (matchedGroup != null) {
        return bloodGroup == matchedGroup;
      }

      return name.contains(query) ||
          bloodGroupLower.contains(query) ||
          distance.contains(query) ||
          location.contains(query);
    }).toList();
  }

  // Fuzzy-match a search query to a blood group, handling common
  // misspellings and aliases (e.g. "positive" → "+", "ab" → "AB+").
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

  void selectBloodGroup(String group) {
    _selectedBloodGroup = group;
    notifyListeners();
  }

  void updateSearch(String value) {
    _searchQuery = value;
    final matchedGroup = _matchBloodGroupFromQuery(value.trim().toLowerCase());
    if (matchedGroup != null) {
      _selectedBloodGroup = matchedGroup;
    }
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
    _subscription?.cancel();
    _authSubscription?.cancel();
    pageController.dispose();
    super.dispose();
  }
}
