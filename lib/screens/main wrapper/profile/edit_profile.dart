import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/profile/profile_provider.dart';
import 'package:blood_connect/utils/profile_image_helper.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:blood_connect/widgets/custom_primary_button.dart';
import 'package:blood_connect/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _EditProfileView();
  }
}

class _EditProfileView extends StatelessWidget {
  const _EditProfileView();

  void _showImageOptions(BuildContext context) {
    final provider = context.read<ProfileProvider>();
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(width * 0.04)),
      ),
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              Padding(
                padding: EdgeInsets.only(top: height * 0.02, bottom: height * 0.01),
                child: Center(
                  child: Container(
                    width: width * 0.1,
                    height: height * 0.005,
                    decoration: BoxDecoration(
                      color: AppColors.borderGrey,
                      borderRadius: BorderRadius.circular(width * 0.005),
                    ),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.primaryRed,
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  provider.pickFromGallery();
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.primaryRed,
                ),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  provider.pickFromCamera();
                },
              ),
              if (provider.profileImage != null ||
                  (provider.userData['image'] != null &&
                      provider.userData['image']!.isNotEmpty))
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text(
                    'Remove Photo',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    provider.removeProfileImage();
                  },
                ),
              SizedBox(height: height * 0.04),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.watch<ProfileProvider>();

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Responsive.maxContentWidth),
          child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
          child: Form(
            key: provider.editFormKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: height * 0.01),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomBackButton(),
                    Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize: width * 0.048,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(width: width * 0.1),
                  ],
                ),

                SizedBox(height: height * 0.03),

                // 🟢 SAFE AVATAR
                Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Consumer<ProfileProvider>(
                        builder: (context, p, _) {
                          final imageProvider = ProfileImageHelper.resolve(
                            localFile: p.profileImage,
                            savedImage: p.userData['image'],
                          );

                          return CircleAvatar(
                            radius: width * 0.12,
                            backgroundColor: AppColors.lightRed,
                            backgroundImage: imageProvider,
                            child: imageProvider == null
                                ? Icon(
                                    Icons.person_rounded,
                                    size: width * 0.12,
                                    color: AppColors.primaryRed,
                                  )
                                : null,
                          );
                        },
                      ),
                      Positioned(
                        bottom: 0,
                        right: -4,
                        child: InkWell(
                          onTap: () => _showImageOptions(context),
                          borderRadius: BorderRadius.circular(width * 0.1),
                          child: Container(
                            padding: EdgeInsets.all(width * 0.015),
                            decoration: BoxDecoration(
                              color: AppColors.primaryRed,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Icon(
                              Icons.camera_alt_rounded,
                              size: width * 0.035,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: height * 0.04),

                Text(
                  'Full Name',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.01),
                CustomTextField(
                  controller: provider.nameController,
                  hintText: 'Enter your full name',
                  prefixIcon: Icons.person_outline_rounded,
                  textInputAction: TextInputAction.next,
                  validator: provider.validateName,
                ),

                SizedBox(height: height * 0.02),

                Text(
                  'Email Address',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.01),
                CustomTextField(
                  controller: provider.emailController,
                  hintText: 'Enter email address',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: provider.validateEmail,
                ),

                SizedBox(height: height * 0.02),

                Text(
                  'Phone Number',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.01),
                CustomTextField(
                  controller: provider.phoneController,
                  hintText: 'Enter phone number',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: provider.validatePhone,
                ),

                SizedBox(height: height * 0.02),

                Text(
                  'Age',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.01),
                CustomTextField(
                  controller: provider.ageController,
                  hintText: 'Enter your age (e.g. 25)',
                  prefixIcon: Icons.cake_outlined,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: provider.validateAge,
                ),

                SizedBox(height: height * 0.02),

                Text(
                  'Blood Group',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.01),
                DropdownButtonFormField<String>(
                  initialValue: provider.selectedBloodGroup,
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary,
                  ),
                  style: TextStyle(
                    fontSize: width * 0.038,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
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
                  items: provider.bloodGroups.map((group) {
                    return DropdownMenuItem(value: group, child: Text(group));
                  }).toList(),
                  onChanged: (val) =>
                      context.read<ProfileProvider>().selectBloodGroup(val),
                ),

                SizedBox(height: height * 0.02),

                Text(
                  'Gender',
                  style: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.01),
                DropdownButtonFormField<String>(
                  initialValue: provider.selectedGender,
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary,
                  ),
                  style: TextStyle(
                    fontSize: width * 0.038,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.wc_outlined,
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
                  items: provider.genderOptions.map((gender) {
                    return DropdownMenuItem(value: gender, child: Text(gender));
                  }).toList(),
                  onChanged: (val) =>
                      context.read<ProfileProvider>().selectGender(val),
                ),

                SizedBox(height: height * 0.02),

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
                  hintText: 'City, Country',
                  prefixIcon: Icons.location_on_outlined,
                  textInputAction: TextInputAction.done,
                  validator: provider.validateLocation,
                ),

                SizedBox(height: height * 0.04),

                CustomPrimaryButton(
                  text: provider.isLoading ? 'Saving...' : 'Save Changes',
                  isLoading: provider.isLoading,
                  onTap: provider.isLoading
                      ? null
                      : () => context
                            .read<ProfileProvider>()
                            .saveProfileChanges(context),
                ),

                SizedBox(height: height * 0.04),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);
  }
}
