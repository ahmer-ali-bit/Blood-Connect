import 'dart:convert';
import 'dart:io';
import 'package:blood_connect/providers/find%20donors/find_donors_provider.dart';
import 'package:blood_connect/providers/request/others_requests_provider.dart';
import 'package:blood_connect/providers/request/request_provider.dart';
import 'package:blood_connect/services/auth_services.dart';
import 'package:blood_connect/utils/app_validator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProfileProvider extends ChangeNotifier {
  final GlobalKey<FormState> editFormKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  String _selectedBloodGroup = 'O+';
  String _selectedGender = 'Male';
  bool _isLoading = false;
  bool _isFetching = true;

  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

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

  final List<String> genderOptions = const ['Male', 'Female', 'Other'];

  String get selectedBloodGroup => _selectedBloodGroup;
  String get selectedGender => _selectedGender;
  bool get isLoading => _isLoading;
  bool get isFetching => _isFetching;
  File? get profileImage => _profileImage;

  Map<String, String> userData = {
    'name': 'Loading...',
    'email': '',
    'phone': '',
    'bloodGroup': 'O+',
    'location': '',
    'age': '18',
    'gender': 'Male',
    'lastDonation': 'Never',
    'totalDonations': '0 Times',
    'donorSince': '2024',
    'image': '',
  };

  // 🟢 CONSTRUCTOR WITH AUTO-FETCH LISTENER
  ProfileProvider() {
    fetchUserData();

    // 🟢 LISTEN TO AUTH CHANGES (Login/Logout detect karke auto-data reload)
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user != null) {
        fetchUserData(); // User login hote hi Firestore se real data load hoga
      }
    });
  }

  // 🔹 FETCH USER DATA FROM FIRESTORE
  Future<void> fetchUserData() async {
    _isFetching = true;
    notifyListeners();

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final data = await AuthServices.getUserData(user.uid);
        if (data != null) {
          userData = {
            'name': data['name']?.toString() ?? 'User',
            'email': data['email']?.toString() ?? user.email ?? '',
            'phone': data['phone']?.toString() ?? '',
            'bloodGroup': data['bloodGroup']?.toString() ?? 'O+',
            'location': data['location']?.toString() ?? '',
            'age': data['age']?.toString() ?? '18',
            'gender': data['gender']?.toString() ?? 'Male',
            'lastDonation': data['lastDonation']?.toString() ?? 'Never',
            'totalDonations': data['totalDonations']?.toString() ?? '0 Times',
            'donorSince': data['donorSince']?.toString() ?? '2024',
            'image': data['image']?.toString() ?? '',
          };

          _profileImage = null;
          _initControllers();
        }
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }

  void _initControllers() {
    nameController.text = userData['name'] ?? '';
    emailController.text = userData['email'] ?? '';
    phoneController.text = userData['phone'] ?? '';
    ageController.text = userData['age'] ?? '18';
    locationController.text = userData['location'] ?? '';
    _selectedBloodGroup = userData['bloodGroup'] ?? 'O+';

    final loadedGender = userData['gender'];
    if (loadedGender != null && genderOptions.contains(loadedGender)) {
      _selectedGender = loadedGender;
    } else {
      _selectedGender = 'Male';
    }
  }

  void selectBloodGroup(String? group) {
    if (group == null) return;
    _selectedBloodGroup = group;
    notifyListeners();
  }

  void selectGender(String? gender) {
    if (gender == null) return;
    _selectedGender = gender;
    notifyListeners();
  }

  // 🔹 IMAGE PICKER
  Future<void> pickFromGallery() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 300,
        maxHeight: 300,
        imageQuality: 50,
      );
      if (file == null) return;
      _profileImage = File(file.path);
      notifyListeners();
    } catch (e) {
      debugPrint('Gallery pick error: $e');
    }
  }

  Future<void> pickFromCamera() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 300,
        maxHeight: 300,
        imageQuality: 50,
      );
      if (file == null) return;
      _profileImage = File(file.path);
      notifyListeners();
    } catch (e) {
      debugPrint('Camera pick error: $e');
    }
  }

  void removeProfileImage() {
    _profileImage = null;
    userData['image'] = '';
    notifyListeners();
  }

  // 🟢 SAVE PROFILE TO FIRESTORE
  Future<void> saveProfileChanges(BuildContext context) async {
    if (!(editFormKey.currentState?.validate() ?? false)) return;

    _isLoading = true;
    notifyListeners();

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw 'User not logged in';

      String imageBase64 = userData['image'] ?? '';

      if (_profileImage != null) {
        final bytes = await _profileImage!.readAsBytes();
        imageBase64 = base64Encode(bytes);
      }

      // Firestore Update
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
            'name': nameController.text.trim(),
            'email': emailController.text.trim(),
            'phone': phoneController.text.trim(),
            'age': ageController.text.trim(),
            'location': locationController.text.trim(),
            'bloodGroup': _selectedBloodGroup,
            'gender': _selectedGender,
            'image': imageBase64,
          });

      userData = {
        ...userData,
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'age': ageController.text.trim(),
        'location': locationController.text.trim(),
        'bloodGroup': _selectedBloodGroup,
        'gender': _selectedGender,
        'image': imageBase64,
      };

      _profileImage = null;
      notifyListeners();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      debugPrint('Save error: $e');
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout(BuildContext context) async {
    // 🟢 STEP 1: Sabhi Firestore Streams pehle SAFELY CANCEL karein
    _safeResetStreams(context);

    // 🟢 STEP 2: 300ms delay - Native cleanup complete hone dein
    await Future.delayed(const Duration(milliseconds: 300));

    // 🟢 STEP 3: Ab safely Firebase Sign Out karein
    try {
      await AuthServices.logout();
    } catch (e) {
      debugPrint('Firebase logout error: $e');
    }

    // 🟢 STEP 4: Local Profile State Reset
    _profileImage = null;
    userData = {
      'name': 'Loading...',
      'email': '',
      'phone': '',
      'bloodGroup': 'O+',
      'location': '',
      'age': '18',
      'gender': 'Male',
      'lastDonation': 'Never',
      'totalDonations': '0 Times',
      'donorSince': '2024',
      'image': '',
    };
    notifyListeners();
  }

  // 🟢 Safe stream reset helper method
  void _safeResetStreams(BuildContext context) {
    try {
      context.read<RequestsProvider>().resetOnLogout();
    } catch (_) {}

    try {
      context.read<OthersRequestsProvider>().resetOnLogout();
    } catch (_) {}

    try {
      context.read<DonorsProvider>().resetOnLogout();
    } catch (_) {}
  }

  String? validateName(String? value) => AppValidators.validateName(value);
  String? validateEmail(String? value) => AppValidators.validateEmail(value);
  String? validatePhone(String? value) =>
      AppValidators.validateDetailedEmailOrPhone(value);
  String? validateAge(String? value) => AppValidators.validateAge(value);
  String? validateLocation(String? value) =>
      AppValidators.validateLocation(value);

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    ageController.dispose();
    locationController.dispose();
    super.dispose();
  }
}
