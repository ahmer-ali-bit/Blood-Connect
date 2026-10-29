import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/main%20wrapper/main_wrapper_provider.dart';
import 'package:blood_connect/screens/main%20wrapper/community/community.dart';
import 'package:blood_connect/screens/main%20wrapper/find%20donor/find_donors.dart';
import 'package:blood_connect/screens/main%20wrapper/home/home.dart';
import 'package:blood_connect/screens/main%20wrapper/profile/profile_and_setting.dart';
import 'package:blood_connect/screens/main%20wrapper/patient/patient_requests.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MainWrapperScreen extends StatelessWidget {
  const MainWrapperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MainWrapperProvider(),
      child: const _MainWrapperView(),
    );
  }
}

class _MainWrapperView extends StatelessWidget {
  const _MainWrapperView();

  static const List<Widget> _screens = [
    HomeScreen(),
    FindDonorsScreen(),
    PatientScreen(), // ✅ Replaced BloodRequestsScreen with PatientScreen
    CommunityScreen(),
    ProfileSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MainWrapperProvider>();

    final Widget pageBody = PageView(
      controller: provider.pageController,
      onPageChanged: (index) =>
          context.read<MainWrapperProvider>().onPageChanged(index),
      physics: const NeverScrollableScrollPhysics(),
      children: _screens,
    );

    final Widget bottomBar = _CustomBottomBar(
      currentIndex: provider.currentIndex,
      onTap: (index) => context.read<MainWrapperProvider>().changeTab(index),
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundOffWhite,
      body: pageBody,
      bottomNavigationBar: bottomBar,
    );
  }
}

class _CustomBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _CustomBottomBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryNavy,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.02,
            vertical: height * 0.01,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                isActive: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.search_rounded,
                label: 'Find Donors',
                isActive: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.medical_services_rounded, // ✅ Patient icon
                label: 'Patient', // ✅ Renamed
                isActive: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _NavItem(
                icon: Icons.groups_rounded,
                label: 'Community',
                isActive: currentIndex == 3,
                onTap: () => onTap(3),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: 'Profile',
                isActive: currentIndex == 4,
                onTap: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;
    final color = isActive
        ? AppColors.primaryRed
        : AppColors.navigationInactive;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.03,
              vertical: height * 0.005,
            ),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.lightRed.withValues(alpha: 0.16)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(width * 0.04),
            ),
            child: Icon(icon, color: color, size: width * 0.06),
          ),
          SizedBox(height: height * 0.004),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: width * 0.026,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          if (isActive) ...[
            SizedBox(height: height * 0.003),
            Container(
              width: width * 0.04,
              height: width * 0.01,
              decoration: BoxDecoration(
                color: AppColors.primaryRed,
                borderRadius: BorderRadius.circular(width * 0.01),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
