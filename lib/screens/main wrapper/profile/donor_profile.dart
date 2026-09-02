import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/screens/main%20wrapper/profile/donation_history.dart';
import 'package:blood_connect/utils/profile_image_helper.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/utils/url_helper.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';

class DonorProfileScreen extends StatelessWidget {
  final Map<String, String> donor;
  final VoidCallback? onBackTap;

  const DonorProfileScreen({super.key, required this.donor, this.onBackTap});

  // ─────────────────────────────────────────────
  // 🟢 STEP 5: Safe navigator for donor's history
  // ─────────────────────────────────────────────
  void _openHistory(BuildContext context) {
    final id = donor['id']?.toString().trim() ?? '';

    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Donor ID missing. Please reopen this profile from Find Donors.',
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DonationHistoryScreen(
          userId: id, // 🟢 Real donor id (not current user)
          userName: donor['name'],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageProvider = ProfileImageHelper.resolve(
      savedImage: donor['image'],
    );

    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Responsive.maxContentWidth),
          child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
          child: Column(
            children: [
              // 🔹 Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CustomBackButton(),
                  Text(
                    'Donor Profile',
                    style: TextStyle(
                      fontSize: width * 0.048,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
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

              // 🔹 Avatar
              CircleAvatar(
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
              ),

              SizedBox(height: height * 0.018),

              // 🔹 Name
              Text(
                donor['name'] ?? 'Donor Name',
                style: TextStyle(
                  fontSize: width * 0.055,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: height * 0.006),

              // 🔹 Email
              Text(
                donor['email'] ?? 'donor@email.com',
                style: TextStyle(
                  fontSize: width * 0.033,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: height * 0.004),

              // 🔹 Phone
              Text(
                donor['phone'] ?? '+92 300 1234567',
                style: TextStyle(
                  fontSize: width * 0.033,
                  color: AppColors.textSecondary,
                ),
              ),

              SizedBox(height: height * 0.015),

              // 🔹 Blood Badge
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
                  '${donor['bloodGroup'] ?? 'O+'} Positive',
                  style: TextStyle(
                    color: AppColors.primaryRed,
                    fontWeight: FontWeight.bold,
                    fontSize: width * 0.033,
                  ),
                ),
              ),

              SizedBox(height: height * 0.03),

              // 🔹 Age
              _InfoTile(
                icon: Icons.person_outline,
                label: 'Age',
                value: donor['age'] ?? '25',
              ),

              // 🔹 Gender
              _InfoTile(
                icon: Icons.wc_outlined,
                label: 'Gender',
                value: donor['gender'] ?? 'Female',
              ),

              // 🔹 Last Donation → Opens Donor's History (Safe)
              _InfoTile(
                icon: Icons.calendar_today_outlined,
                label: 'Last Donation',
                value: donor['lastDonation'] ?? '—',
                showArrow: true,
                onTap: () => _openHistory(context),
              ),

              // 🔹 Total Donations → Opens Donor's History (Safe)
              _InfoTile(
                icon: Icons.water_drop_outlined,
                label: 'Total Donations',
                value: donor['totalDonations'] ?? '0 Times',
                showArrow: true,
                onTap: () => _openHistory(context),
              ),

              // 🔹 Donor Since
              _InfoTile(
                icon: Icons.badge_outlined,
                label: 'Donor Since',
                value: donor['donorSince'] ?? 'Jan 2023',
              ),

              // 🔹 Location
              _InfoTile(
                icon: Icons.location_on_outlined,
                label: 'Location',
                value: donor['location'] ?? 'Lahore, Pakistan',
              ),

              SizedBox(height: height * 0.04),

              // 🔹 Call Button
              SizedBox(
                width: double.infinity,
                height: height * 0.06,
                child: ElevatedButton.icon(
                  onPressed: () {
                    UrlHelper.makePhoneCall(
                      context,
                      donor['phone'] ?? donor['requesterPhone'],
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(width * 0.03),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.phone_rounded, color: Colors.white),
                  label: Text(
                    'Call Donor',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: width * 0.042,
                    ),
                  ),
                ),
              ),

              SizedBox(height: height * 0.03),
            ],
          ),
        ),
      ),
    ),
  ),
);
  }
}

// =====================================================
// 📌 Info Tile (Right-aligned + Optional Arrow)
// =====================================================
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

    return Padding(
      padding: EdgeInsets.only(bottom: height * 0.012),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(width * 0.03),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(width * 0.03),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.035,
              vertical: height * 0.016,
            ),
            decoration: BoxDecoration(
              color: AppColors.backgroundWhite,
              borderRadius: BorderRadius.circular(width * 0.03),
              border: Border.all(color: AppColors.borderGrey),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primaryRed, size: width * 0.055),
                SizedBox(width: width * 0.035),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: width * 0.035,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(width: width * 0.02),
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
