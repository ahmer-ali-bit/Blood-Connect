import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/profile/profile_provider.dart';
import 'package:blood_connect/screens/auth/login.dart';
import 'package:blood_connect/screens/main%20wrapper/profile/app_info_pages.dart';
import 'package:blood_connect/screens/main%20wrapper/profile/donation_history.dart';
import 'package:blood_connect/screens/main%20wrapper/profile/edit_profile.dart';
import 'package:blood_connect/screens/main%20wrapper/profile/notification.dart';
import 'package:blood_connect/screens/main%20wrapper/profile/user_profile.dart';
import 'package:blood_connect/utils/profile_image_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Global ProfileProvider from main.dart — local provider mat banao
    return const _ProfileSettingsView();
  }
}

class _ProfileSettingsView extends StatelessWidget {
  const _ProfileSettingsView();

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    final provider = context.watch<ProfileProvider>();
    final user = provider.userData;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
          child: Column(
            children: [
              SizedBox(height: height * 0.02),

              // ── Title ──
              const Text(
                'Profile & Settings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              SizedBox(height: height * 0.035),

              // ── User header → My Profile ──
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => UserProfileScreen(user: user),
                    ),
                  );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: height * 0.008),
                  child: Row(
                    children: [
                      // 🟢 Safe avatar (File / Network / Asset / Base64)
                      Consumer<ProfileProvider>(
                        builder: (context, profileProvider, child) {
                          final imageProvider = ProfileImageHelper.resolve(
                            localFile: profileProvider.profileImage,
                            savedImage: profileProvider.userData['image'],
                          );

                          return CircleAvatar(
                            radius: width * 0.09,
                            backgroundColor: AppColors.lightRed,
                            backgroundImage: imageProvider,
                            child: imageProvider == null
                                ? Icon(
                                    Icons.person_rounded,
                                    size: width * 0.1,
                                    color: AppColors.primaryRed,
                                  )
                                : null,
                          );
                        },
                      ),

                      SizedBox(width: width * 0.04),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (user['name'] != null &&
                                      user['name']!.trim().isNotEmpty)
                                  ? user['name']!
                                  : 'User',
                              style: TextStyle(
                                fontSize: width * 0.045,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: height * 0.004),
                            const Text(
                              'View Profile',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: height * 0.02),
              const Divider(color: AppColors.borderGrey, thickness: 1),
              SizedBox(height: height * 0.01),

              // ── Account ──
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Account',
                  style: TextStyle(
                    fontSize: width * 0.032,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              SizedBox(height: height * 0.008),

              _SettingsTile(
                icon: Icons.person_outline_rounded,
                title: 'Personal Information',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EditProfileScreen(),
                    ),
                  );
                },
              ),

              _SettingsTile(
                icon: Icons.history_rounded,
                title: 'Donation History',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DonationHistoryScreen(),
                    ),
                  );
                },
              ),

              _SettingsTile(
                icon: Icons.notifications_none_rounded,
                title: 'Notification Settings',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationSettingsScreen(),
                    ),
                  );
                },
              ),

              SizedBox(height: height * 0.015),
              const Divider(color: AppColors.borderGrey, thickness: 1),
              SizedBox(height: height * 0.01),

              // ── Support ──
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Support',
                  style: TextStyle(
                    fontSize: width * 0.032,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              SizedBox(height: height * 0.008),

              _SettingsTile(
                icon: Icons.shield_outlined,
                title: 'Privacy Policy',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  );
                },
              ),

              _SettingsTile(
                icon: Icons.description_outlined,
                title: 'Terms & Conditions',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TermsAndConditionsScreen(),
                    ),
                  );
                },
              ),

              _SettingsTile(
                icon: Icons.help_outline_rounded,
                title: 'Help & Support',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HelpSupportScreen(),
                    ),
                  );
                },
              ),

              _SettingsTile(
                icon: Icons.info_outline_rounded,
                title: 'About BloodConnect',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AboutBloodConnectScreen(),
                    ),
                  );
                },
              ),

              SizedBox(height: height * 0.04),

              // ── Logout ──
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => _showLogoutDialog(context),
                  child: const Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryRed,
                    ),
                  ),
                ),
              ),

              SizedBox(height: height * 0.03),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);

                // Firebase + local profile clear
                await context.read<ProfileProvider>().logout(context);

                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              child: const Text(
                'Logout',
                style: TextStyle(
                  color: AppColors.primaryRed,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
// Settings row tile
// ─────────────────────────────────────────────
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: height * 0.018,
            horizontal: width * 0.01,
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textSecondary, size: 24),
              SizedBox(width: width * 0.04),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: width * 0.038,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
