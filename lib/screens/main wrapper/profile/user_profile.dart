import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/profile/profile_provider.dart';
import 'package:blood_connect/screens/main%20wrapper/profile/donation_history.dart';
import 'package:blood_connect/screens/main%20wrapper/profile/edit_profile.dart';
import 'package:blood_connect/utils/profile_image_helper.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:blood_connect/widgets/custom_primary_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserProfileScreen extends StatelessWidget {
  final Map<String, String> user;

  const UserProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;

    return Scaffold(
      backgroundColor: AppColors.backgroundOffWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
          child: Column(
            children: [
              SizedBox(height: height * 0.01),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CustomBackButton(),
                  Text(
                    'My Profile',
                    style: TextStyle(
                      fontSize: width * 0.048,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.more_vert,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),

              SizedBox(height: height * 0.02),

              Consumer<ProfileProvider>(
                builder: (context, p, _) {
                  final imageProvider = ProfileImageHelper.resolve(
                    localFile: p.profileImage,
                    savedImage: p.userData['image'],
                  );
                  return CircleAvatar(
                    radius: width * 0.14,
                    backgroundColor: AppColors.lightRed,
                    backgroundImage: imageProvider,
                    child: imageProvider == null
                        ? Icon(
                            Icons.person_rounded,
                            size: width * 0.14,
                            color: AppColors.primaryRed,
                          )
                        : null,
                  );
                },
              ),
              SizedBox(height: height * 0.018),

              Text(
                user['name'] ?? 'User Name',
                style: TextStyle(
                  fontSize: width * 0.055,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: height * 0.006),
              Text(
                user['email'] ?? 'user@email.com',
                style: TextStyle(
                  fontSize: width * 0.033,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: height * 0.004),
              Text(
                user['phone'] ?? '+92 300 0000000',
                style: TextStyle(
                  fontSize: width * 0.033,
                  color: AppColors.textSecondary,
                ),
              ),

              SizedBox(height: height * 0.015),

              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.04,
                  vertical: height * 0.008,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightRed,
                  borderRadius: BorderRadius.circular(width * 0.05),
                ),
                child: Text(
                  '${user['bloodGroup'] ?? 'O+'} Positive',
                  style: TextStyle(
                    color: AppColors.primaryRed,
                    fontWeight: FontWeight.bold,
                    fontSize: width * 0.033,
                  ),
                ),
              ),

              SizedBox(height: height * 0.03),

              _InfoTile(
                icon: Icons.person_outline,
                label: 'Age',
                value: user['age'] ?? '26',
              ),
              _InfoTile(
                icon: Icons.wc_outlined,
                label: 'Gender',
                value: user['gender'] ?? 'Female',
              ),
              _InfoTile(
                icon: Icons.calendar_today_outlined,
                label: 'Last Donation',
                value: user['lastDonation'] ?? '15 May 2024',
                showArrow: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DonationHistoryScreen(),
                    ),
                  );
                },
              ),
              _InfoTile(
                icon: Icons.water_drop_outlined,
                label: 'Total Donations',
                value: user['totalDonations'] ?? '5 Times',
                showArrow: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DonationHistoryScreen(),
                    ),
                  );
                },
              ),
              _InfoTile(
                icon: Icons.badge_outlined,
                label: 'Donor Since',
                value: user['donorSince'] ?? 'Jan 2023',
              ),
              _InfoTile(
                icon: Icons.location_on_outlined,
                label: 'Location',
                value: user['location'] ?? 'Lahore, Pakistan',
              ),

              SizedBox(height: height * 0.04),

              CustomPrimaryButton(
                text: 'Edit Profile',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EditProfileScreen(),
                    ),
                  );
                },
              ),

              SizedBox(height: height * 0.03),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showArrow;
  final VoidCallback? onTap;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.showArrow = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    return Container(
      margin: EdgeInsets.only(bottom: height * 0.012),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(width * 0.03),
        border: Border.all(color: AppColors.borderGrey),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(width * 0.03),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.035,
              vertical: height * 0.016,
            ),
            child: Row(
              children: [
                Container(
                  width: width * 0.09,
                  height: width * 0.09,
                  decoration: BoxDecoration(
                    color: AppColors.lightRed.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(width * 0.02),
                  ),
                  child: Icon(icon, color: AppColors.primaryRed, size: width * 0.045),
                ),
                SizedBox(width: width * 0.035),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: width * 0.035,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: width * 0.035,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (showArrow) ...[
                  SizedBox(width: width * 0.02),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: width * 0.035,
                    color: AppColors.textSecondary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
