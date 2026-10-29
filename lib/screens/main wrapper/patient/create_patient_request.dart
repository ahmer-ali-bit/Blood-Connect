import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/patient/create_patient_provider.dart';
import 'package:blood_connect/providers/profile/profile_provider.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:blood_connect/widgets/custom_primary_button.dart';
import 'package:blood_connect/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class CreatePatientRequestScreen extends StatelessWidget {
  const CreatePatientRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String initialPhone =
        context.read<ProfileProvider>().userData['phone'] ?? '';

    return ChangeNotifierProvider(
      create: (_) => CreatePatientProvider(initialPhone: initialPhone),
      child: const _CreatePatientView(),
    );
  }
}

class _CreatePatientView extends StatelessWidget {
  const _CreatePatientView();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.watch<CreatePatientProvider>();

    return Scaffold(
      backgroundColor: AppColors.backgroundOffWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
          child: Form(
            key: provider.formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: height * 0.015),

                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomBackButton(),
                    Text(
                      'New Patient Request',
                      style: TextStyle(
                        fontSize: width * 0.046,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    SizedBox(width: width * 0.1),
                  ],
                ),

                SizedBox(height: height * 0.03),

                // Blood Group Selector
                Text(
                  'Select Blood Group',
                  style: TextStyle(
                    fontSize: width * 0.038,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.015),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: provider.bloodGroups.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: height * 0.012,
                    crossAxisSpacing: width * 0.025,
                    childAspectRatio: 1.9,
                  ),
                  itemBuilder: (context, index) {
                    final group = provider.bloodGroups[index];
                    final isSelected = provider.selectedBloodGroup == group;
                    return InkWell(
                      borderRadius: BorderRadius.circular(width * 0.02),
                      onTap: () => context
                          .read<CreatePatientProvider>()
                          .selectBloodGroup(group),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryRed
                              : AppColors.backgroundWhite,
                          borderRadius: BorderRadius.circular(width * 0.02),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primaryRed
                                : AppColors.borderGrey,
                          ),
                        ),
                        child: Text(
                          group,
                          style: TextStyle(
                            fontSize: width * 0.038,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  },
                ),

                SizedBox(height: height * 0.03),

                // Patient Name
                _label('Patient Name', width),
                SizedBox(height: height * 0.01),
                CustomTextField(
                  controller: provider.patientNameController,
                  hintText: 'Enter patient full name',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: provider.validatePatientName,
                ),

                SizedBox(height: height * 0.02),

                // Hospital Name
                _label('Hospital Name', width),
                SizedBox(height: height * 0.01),
                CustomTextField(
                  controller: provider.hospitalController,
                  hintText: 'Enter hospital name',
                  prefixIcon: Icons.local_hospital_outlined,
                  validator: provider.validateHospital,
                ),

                SizedBox(height: height * 0.02),

                // Disease
                _label('Disease / Reason', width),
                SizedBox(height: height * 0.01),
                CustomTextField(
                  controller: provider.diseaseController,
                  hintText: 'e.g. Thalassemia, Surgery, Accident',
                  prefixIcon: Icons.medical_information_outlined,
                  validator: provider.validateDisease,
                ),

                SizedBox(height: height * 0.02),

                // Gender Dropdown
                _label('Gender', width),
                SizedBox(height: height * 0.01),
                _buildDropdown(
                  value: provider.selectedGender,
                  items: provider.genderOptions,
                  icon: Icons.wc_outlined,
                  onChanged: (val) =>
                      context.read<CreatePatientProvider>().selectGender(val),
                  width: width,
                  height: height,
                ),

                SizedBox(height: height * 0.02),

                // Location
                _label('Location', width),
                SizedBox(height: height * 0.01),
                CustomTextField(
                  controller: provider.locationController,
                  hintText: 'Enter location (e.g. Lodhran)',
                  prefixIcon: Icons.location_on_outlined,
                  validator: provider.validateLocation,
                ),

                SizedBox(height: height * 0.02),

                // Contact Number
                _label('Contact Number', width),
                SizedBox(height: height * 0.01),
                CustomTextField(
                  controller: provider.phoneController,
                  hintText: 'Enter contact number',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: provider.validatePhone,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
                    LengthLimitingTextInputFormatter(15),
                  ],
                ),

                SizedBox(height: height * 0.02),

                // Units Required
                _label('Units Required', width),
                SizedBox(height: height * 0.01),
                _buildDropdown(
                  value: provider.selectedUnits,
                  items: provider.unitsList,
                  icon: Icons.water_drop_outlined,
                  onChanged: (val) =>
                      context.read<CreatePatientProvider>().selectUnits(val),
                  width: width,
                  height: height,
                ),

                SizedBox(height: height * 0.02),

                // Mark as Urgent
                Row(
                  children: [
                    Checkbox(
                      value: provider.isUrgent,
                      activeColor: AppColors.primaryRed,
                      onChanged: (v) =>
                          context.read<CreatePatientProvider>().toggleUrgent(v),
                    ),
                    Text(
                      'Mark as Urgent',
                      style: TextStyle(
                        fontSize: width * 0.035,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: height * 0.03),

                // Submit Button
                CustomPrimaryButton(
                  text: provider.isLoading
                      ? 'Submitting...'
                      : 'Submit Patient Request',
                  isLoading: provider.isLoading,
                  onTap: provider.isLoading
                      ? null
                      : () => context
                            .read<CreatePatientProvider>()
                            .submitPatientRequest(context),
                ),

                SizedBox(height: height * 0.03),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text, double width) {
    return Text(
      text,
      style: TextStyle(
        fontSize: width * 0.035,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
    required double width,
    required double height,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      icon: const Icon(
        Icons.keyboard_arrow_down,
        color: AppColors.textSecondary,
      ),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppColors.textSecondary),
        contentPadding: EdgeInsets.symmetric(
          vertical: height * 0.018,
          horizontal: width * 0.04,
        ),
        filled: true,
        fillColor: AppColors.backgroundWhite,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(width * 0.03),
          borderSide: const BorderSide(color: AppColors.borderGrey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(width * 0.03),
          borderSide: const BorderSide(color: AppColors.borderGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(width * 0.03),
          borderSide: const BorderSide(color: AppColors.primaryRed),
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem(value: item, child: Text(item));
      }).toList(),
      onChanged: onChanged,
    );
  }
}
