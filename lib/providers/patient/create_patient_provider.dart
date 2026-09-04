import 'package:blood_connect/services/patient_service.dart';
import 'package:blood_connect/utils/app_validator.dart';
import 'package:flutter/material.dart';

class CreatePatientProvider extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController patientNameController = TextEditingController();
  final TextEditingController hospitalController = TextEditingController();
  final TextEditingController diseaseController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController whatsappController =
      TextEditingController(); // ✅ WhatsApp Controller

  String _selectedBloodGroup = 'A+';
  String _selectedGender = 'Male';
  String _selectedUnits = '1 Unit';
  bool _isUrgent = false;
  bool _isLoading = false;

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
  final List<String> unitsList = const [
    '1 Unit',
    '2 Units',
    '3 Units',
    '4 Units',
    '5+ Units',
  ];

  String get selectedBloodGroup => _selectedBloodGroup;
  String get selectedGender => _selectedGender;
  String get selectedUnits => _selectedUnits;
  bool get isUrgent => _isUrgent;
  bool get isLoading => _isLoading;

  CreatePatientProvider({required String initialPhone}) {
    if (initialPhone.isNotEmpty) {
      phoneController.text = initialPhone;
      whatsappController.text = initialPhone; // Default-prefill WhatsApp
    }
  }

  void selectBloodGroup(String group) {
    _selectedBloodGroup = group;
    notifyListeners();
  }

  void selectGender(String? gender) {
    if (gender == null) return;
    _selectedGender = gender;
    notifyListeners();
  }

  void selectUnits(String? units) {
    if (units == null) return;
    _selectedUnits = units;
    notifyListeners();
  }

  void toggleUrgent(bool? value) {
    _isUrgent = value ?? false;
    notifyListeners();
  }

  String? validatePatientName(String? v) {
    if (v == null || v.trim().isEmpty) return 'Patient name is required';
    if (v.trim().length < 2) return 'Enter a valid patient name';
    return null;
  }

  String? validateHospital(String? v) {
    if (v == null || v.trim().isEmpty) return 'Hospital name is required';
    return null;
  }

  String? validateDisease(String? v) {
    if (v == null || v.trim().isEmpty) return 'Disease/reason is required';
    return null;
  }

  String? validateLocation(String? v) => AppValidators.validateLocation(v);

  String? validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Contact number is required';
    final trimmed = v.trim().replaceAll(RegExp(r'[\s-]'), '');
    if (trimmed.length < 10) return 'Please enter a valid phone number';
    if (!RegExp(r'^[0-9+]+$').hasMatch(trimmed)) {
      return 'Phone number can only contain digits';
    }
    return null;
  }

  // ✅ WhatsApp Validator
  String? validateWhatsapp(String? v) {
    if (v == null || v.trim().isEmpty) return 'WhatsApp number is required';
    final trimmed = v.trim().replaceAll(RegExp(r'[\s-]'), '');
    if (trimmed.length < 10) return 'Please enter a valid WhatsApp number';
    if (!RegExp(r'^[0-9+]+$').hasMatch(trimmed)) {
      return 'WhatsApp number can only contain digits';
    }
    return null;
  }

  Future<void> submitPatientRequest(BuildContext context) async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    _isLoading = true;
    notifyListeners();

    try {
      // ✅ FIXED: Now passing 'whatsappPhone' argument to match PatientService parameters
      await PatientService.createPatientRequest(
        bloodGroup: _selectedBloodGroup,
        patientName: patientNameController.text.trim(),
        hospitalName: hospitalController.text.trim(),
        disease: diseaseController.text.trim(),
        gender: _selectedGender,
        location: locationController.text.trim(),
        units: _selectedUnits,
        contactPhone: phoneController.text.trim(),
        whatsappPhone: whatsappController.text
            .trim(), // ✅ Correctly passed here!
        isUrgent: _isUrgent,
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Patient request submitted successfully!'),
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
    patientNameController.dispose();
    hospitalController.dispose();
    diseaseController.dispose();
    locationController.dispose();
    phoneController.dispose();
    whatsappController.dispose(); // ✅ Disposed properly
    super.dispose();
  }
}
