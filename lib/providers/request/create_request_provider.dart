import 'package:blood_connect/services/blood_request.dart';
import 'package:blood_connect/utils/app_validator.dart';
import 'package:flutter/material.dart';

class CreateRequestProvider extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController hospitalController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  String _selectedBloodGroup = 'A+';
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
  final List<String> unitsList = const [
    '1 Unit',
    '2 Units',
    '3 Units',
    '4 Units',
    '5+ Units',
  ];

  String get selectedBloodGroup => _selectedBloodGroup;
  String get selectedUnits => _selectedUnits;
  bool get isUrgent => _isUrgent;
  bool get isLoading => _isLoading;

  void selectBloodGroup(String group) {
    _selectedBloodGroup = group;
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

  String? validateHospital(String? v) => AppValidators.validateHospitalName(v);
  String? validateLocation(String? v) => AppValidators.validateLocation(v);

  Future<void> submitRequest(BuildContext context) async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    _isLoading = true;
    notifyListeners();

    try {
      await RequestService.createRequest(
        bloodGroup: _selectedBloodGroup,
        hospitalName: hospitalController.text.trim(),
        location: locationController.text.trim(),
        units: _selectedUnits,
        note: noteController.text.trim(),
        isUrgent: _isUrgent,
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Blood request submitted successfully!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context); // back to Requests list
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
    hospitalController.dispose();
    locationController.dispose();
    noteController.dispose();
    super.dispose();
  }
}
