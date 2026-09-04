import 'package:blood_connect/providers/profile/profile_provider.dart';
import 'package:blood_connect/services/blood_request.dart';
import 'package:blood_connect/utils/app_validator.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CreateRequestProvider extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController locationController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController whatsappController =
      TextEditingController(); // ✅ Added WhatsApp Controller

  String _selectedBloodGroup = 'A+';
  String _selectedUnits = '1 Unit';
  bool _isLoading = false;
  bool _isPhonePrefilled = false;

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
  final List<String> unitsList = const [
    '1 Unit',
    '2 Units',
    '3 Units',
    '4 Units',
    '5+ Units',
  ];

  String get selectedBloodGroup => _selectedBloodGroup;
  String get selectedUnits => _selectedUnits;
  bool get isLoading => _isLoading;
  bool get isPhonePrefilled => _isPhonePrefilled;

  // ✅ Constructor loads phone directly from ProfileProvider instantly
  CreateRequestProvider({required String initialPhone}) {
    if (initialPhone.isNotEmpty) {
      phoneController.text = initialPhone;
      whatsappController.text =
          initialPhone; // WhatsApp ko bhi default primary contact number se pre-fill kar rahe hain
      _isPhonePrefilled = true;
    }
  }

  void selectBloodGroup(String group) {
    _selectedBloodGroup = group;
    notifyListeners();
  }

  void selectUnits(String? units) {
    if (units == null) return;
    _selectedUnits = units;
    notifyListeners();
  }

  String? validateLocation(String? v) => AppValidators.validateLocation(v);

  // Primary phone number validation
  String? validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Contact number is required';
    }
    final trimmed = v.trim().replaceAll(RegExp(r'[\s-]'), '');
    if (trimmed.length < 10) {
      return 'Please enter a valid phone number';
    }
    if (!RegExp(r'^[0-9+]+$').hasMatch(trimmed)) {
      return 'Phone number can only contain digits';
    }
    return null;
  }

  // ✅ Added required validator for WhatsApp
  String? validateWhatsapp(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'WhatsApp number is required';
    }
    final trimmed = v.trim().replaceAll(RegExp(r'[\s-]'), '');
    if (trimmed.length < 10) {
      return 'Please enter a valid WhatsApp number';
    }
    if (!RegExp(r'^[0-9+]+$').hasMatch(trimmed)) {
      return 'WhatsApp number can only contain digits';
    }
    return null;
  }

  // 📤 SUBMIT REQUEST ACTION
  Future<void> submitRequest(BuildContext context) async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    _isLoading = true;
    notifyListeners();

    final String finalContactNumber = phoneController.text.trim();
    final String finalWhatsappNumber = whatsappController.text.trim();

    try {
      // 1. Database level entry (saves request + updates profile users collection)
      await RequestService.createRequest(
        bloodGroup: _selectedBloodGroup,
        location: locationController.text.trim(),
        units: _selectedUnits,
        contactPhone: finalContactNumber,
        whatsappPhone: finalWhatsappNumber, // ✅ Passing WhatsApp to Service
      );

      if (!context.mounted) return;

      // 2. Locally updates the ProfileProvider state
      final profileProvider = context.read<ProfileProvider>();
      profileProvider.updatePhoneNumber(finalContactNumber);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Blood request submitted & profile contact updated!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    locationController.dispose();
    phoneController.dispose();
    whatsappController.dispose(); // ✅ Disposed properly
    super.dispose();
  }
}
