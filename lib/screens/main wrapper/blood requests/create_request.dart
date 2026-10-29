import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/profile/profile_provider.dart';
import 'package:blood_connect/providers/request/create_request_provider.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:blood_connect/widgets/custom_primary_button.dart';
import 'package:blood_connect/widgets/custom_text_field.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class CreateRequestScreen extends StatelessWidget {
  const CreateRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ Load user profile phone as default for prefill (silent, no badge shown)
    final String initialProfilePhone =
        context.read<ProfileProvider>().userData['phone'] ?? '';

    return ChangeNotifierProvider(
      create: (_) => CreateRequestProvider(initialPhone: initialProfilePhone),
      child: const _CreateRequestView(),
    );
  }
}

class _CreateRequestView extends StatelessWidget {
  const _CreateRequestView();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.watch<CreateRequestProvider>();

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

                // ══════════════════════════════════════════════
                // 🔝 HEADER
                // ══════════════════════════════════════════════
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomBackButton(),
                    Text(
                      'Create Request',
                      style: TextStyle(
                        fontSize: width * 0.048,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    SizedBox(width: width * 0.1),
                  ],
                ),

                SizedBox(height: height * 0.03),

                // ══════════════════════════════════════════════
                // 🩸 SELECT BLOOD GROUP
                // ══════════════════════════════════════════════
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
                          .read<CreateRequestProvider>()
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

                // ══════════════════════════════════════════════
                // 📍 LOCATION
                // ══════════════════════════════════════════════
                Text(
                  'Location',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.01),
                CustomTextField(
                  controller: provider.locationController,
                  hintText: 'Enter location (e.g. Lodhran)',
                  prefixIcon: Icons.location_on_outlined,
                  validator: provider.validateLocation,
                ),

                SizedBox(height: height * 0.02),

                // ══════════════════════════════════════════════
                // 📞 CONTACT NUMBER (No badge, clean UI)
                // ══════════════════════════════════════════════
                Text(
                  'Contact Number',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.01),
                CustomTextField(
                  controller: provider.phoneController,
                  hintText: 'Enter your contact number',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: provider.validatePhone,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
                    LengthLimitingTextInputFormatter(15),
                  ],
                ),

                SizedBox(height: height * 0.02),

                // ══════════════════════════════════════════════
                // 💬 WHATSAPP NUMBER (Required Field)
                // ══════════════════════════════════════════════
                Row(
                  children: [
                    Text(
                      'WhatsApp Number',
                      style: TextStyle(
                        fontSize: width * 0.035,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(width: width * 0.015),
                    Text(
                      '*Required',
                      style: TextStyle(
                        fontSize: width * 0.028,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryRed,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: height * 0.01),
                CustomTextField(
                  controller: provider.whatsappController,
                  hintText: 'Enter your active WhatsApp number',
                  prefixIcon: Icons.chat_rounded,
                  keyboardType: TextInputType.phone,
                  validator: provider.validateWhatsapp,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
                    LengthLimitingTextInputFormatter(15),
                  ],
                ),

                SizedBox(height: height * 0.02),

                // ══════════════════════════════════════════════
                // 🩸 UNITS DONATE (Renamed from "Units Required")
                // ══════════════════════════════════════════════
                Text(
                  'Units Donate',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.01),
                DropdownButtonFormField<String>(
                  initialValue: provider.selectedUnits,
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.water_drop_outlined,
                      color: AppColors.textSecondary,
                    ),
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
                  items: provider.unitsList.map((unit) {
                    return DropdownMenuItem(value: unit, child: Text(unit));
                  }).toList(),
                  onChanged: (val) =>
                      context.read<CreateRequestProvider>().selectUnits(val),
                ),

                SizedBox(height: height * 0.05),

                // ══════════════════════════════════════════════
                // 🚀 SUBMIT BUTTON
                // ══════════════════════════════════════════════
                CustomPrimaryButton(
                  text: provider.isLoading ? 'Submitting...' : 'Submit Request',
                  isLoading: provider.isLoading,
                  onTap: provider.isLoading
                      ? null
                      : () => context
                            .read<CreateRequestProvider>()
                            .submitRequest(context),
                ),

                SizedBox(height: height * 0.03),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
