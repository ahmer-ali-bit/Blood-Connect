import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/main%20wrapper/main_wrapper_provider.dart';
import 'package:blood_connect/providers/patient/patient_provider.dart';
import 'package:blood_connect/providers/profile/notification_provider.dart';
import 'package:blood_connect/providers/profile/profile_provider.dart';
import 'package:blood_connect/screens/main%20wrapper/blood%20requests/blood_request.dart';
import 'package:blood_connect/screens/main%20wrapper/home/notification.dart';
import 'package:blood_connect/services/auth_services.dart';
import 'package:blood_connect/utils/profile_image_helper.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/utils/url_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: height * 0.015),

              // ── Header (Location + Notifications + Profile Avatar) ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Home',
                        style: TextStyle(
                          fontSize: width * 0.055,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: height * 0.008),
                      Consumer<ProfileProvider>(
                        builder: (context, profileProvider, child) {
                          final location = profileProvider.userData['location'];
                          final displayLocation =
                              (location != null && location.trim().isNotEmpty)
                              ? location
                              : 'Select location';

                          return Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                color: AppColors.primaryRed,
                                size: width * 0.04,
                              ),
                              SizedBox(width: width * 0.01),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: width * 0.42,
                                ),
                                child: Text(
                                  displayLocation,
                                  style: TextStyle(
                                    fontSize: width * 0.032,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                              Icon(
                                Icons.keyboard_arrow_down,
                                color: AppColors.textSecondary,
                                size: width * 0.045,
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _NotificationIcon(),
                      SizedBox(width: width * 0.03),
                      Consumer<ProfileProvider>(
                        builder: (context, profileProvider, child) {
                          final imageProvider = ProfileImageHelper.resolve(
                            localFile: profileProvider.profileImage,
                            savedImage: profileProvider.userData['image'],
                          );

                          return GestureDetector(
                            onTap: () {
                              context.read<MainWrapperProvider>().changeTab(4);
                            },
                            child: CircleAvatar(
                              radius: width * 0.055,
                              backgroundColor: AppColors.lightRed,
                              backgroundImage: imageProvider,
                              child: imageProvider == null
                                  ? const Icon(
                                      Icons.person,
                                      color: AppColors.primaryRed,
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),

              SizedBox(height: height * 0.03),

              // ── Greetings ──
              Consumer<ProfileProvider>(
                builder: (context, profileProvider, child) {
                  final username = profileProvider.userData['name'] ?? 'User';
                  return Text(
                    'Hi, $username 👋',
                    style: TextStyle(
                      fontSize: width * 0.055,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  );
                },
              ),
              SizedBox(height: height * 0.005),
              Text(
                'Your small step can save lives.',
                style: TextStyle(
                  fontSize: width * 0.032,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),

              SizedBox(height: height * 0.025),

              // ══════════════════════════════════════════════════════
              // 🔒 ROLE-BASED CONTENT
              // ══════════════════════════════════════════════════════
              Consumer<ProfileProvider>(
                builder: (context, profileProvider, child) {
                  final role = profileProvider.userData['role'] ?? 'user';
                  final isAdmin = AuthServices.isAdminOrVolunteer(role);

                  // ═══════════════════════════════════════════════
                  // 🔴 NORMAL USER LAYOUT
                  // ═══════════════════════════════════════════════
                  if (!isAdmin) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Blood Type Status Card
                        const _BloodTypeCard(),
                        SizedBox(height: height * 0.02),

                        // Find Donors Card
                        _FeatureCard(
                          icon: Icons.search_rounded,
                          title: 'Find Donors',
                          subtitle: 'Search Blood Donors',
                          onTap: () {
                            context.read<MainWrapperProvider>().changeTab(1);
                          },
                        ),
                        SizedBox(height: height * 0.015),

                        // Donate Now Card → Blood Requests Tab (Tab 2)
                        _FeatureCard(
                          icon: Icons.volunteer_activism_rounded,
                          title: 'Donate Now',
                          subtitle: 'Save Lives with Your Donation',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BloodRequestsScreen(),
                              ),
                            );
                          },
                        ),

                        // Awareness Card
                        Padding(
                          padding: EdgeInsets.only(top: height * 0.03),
                          child: const _AwarenessCard(),
                        ),
                      ],
                    );
                  }

                  // ═══════════════════════════════════════════════
                  // 🔵 ADMIN/VOLUNTEER LAYOUT
                  // Find Donors + Urgent Patient Requests (with Mark Cleared)
                  // ═══════════════════════════════════════════════
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Find Donors Card
                      _FeatureCard(
                        icon: Icons.search_rounded,
                        title: 'Find Donors',
                        subtitle: 'View All Blood Donors Directory',
                        onTap: () {
                          context.read<MainWrapperProvider>().changeTab(1);
                        },
                      ),

                      SizedBox(height: height * 0.03),

                      // ✅ Urgent Patient Requests (only pending + urgent)
                      Consumer<PatientProvider>(
                        builder: (context, patientProvider, child) {
                          if (patientProvider.isLoading) {
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: height * 0.03,
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryRed,
                                ),
                              ),
                            );
                          }

                          // ✅ Sirf PENDING + URGENT patient requests filter karo
                          // Cleared wale automatically hat jayenge kyunki wo pendingRequests mein nahi hongi
                          final urgentPatients = patientProvider.pendingRequests
                              .where((r) => r['isUrgent'] == true)
                              .take(5)
                              .toList();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header Row
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.medical_services_rounded,
                                        color: AppColors.primaryRed,
                                        size: width * 0.05,
                                      ),
                                      SizedBox(width: width * 0.02),
                                      Text(
                                        'Urgent Patient Requests',
                                        style: TextStyle(
                                          fontSize: width * 0.042,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      context
                                          .read<MainWrapperProvider>()
                                          .changeTab(2);
                                    },
                                    child: Text(
                                      'View All',
                                      style: TextStyle(
                                        fontSize: width * 0.033,
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: height * 0.015),

                              // Empty State
                              if (urgentPatients.isEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(width * 0.04),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightRed.withValues(
                                      alpha: 0.35,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      width * 0.03,
                                    ),
                                  ),
                                  child: Text(
                                    'No urgent patient requests right now.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: width * 0.033,
                                      color: AppColors.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                )
                              else
                                // ✅ Patient Cards with Mark Cleared button
                                Column(
                                  children: urgentPatients.map((patient) {
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        bottom: height * 0.012,
                                      ),
                                      child: _UrgentPatientCard(
                                        patient: patient,
                                        onClearTap: () =>
                                            patientProvider.markAsCleared(
                                              context,
                                              patient['id'],
                                            ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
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

// ══════════════════════════════════════════════════════
// 🔔 NOTIFICATION ICON WIDGET
// ══════════════════════════════════════════════════════
class _NotificationIcon extends StatelessWidget {
  const _NotificationIcon();

  @override
  Widget build(BuildContext context) {
    final width = Responsive.mobileSize(context).width;
    final notifications = NotificationProvider.instance;

    return AnimatedBuilder(
      animation: notifications,
      builder: (context, _) {
        final unreadCount = notifications.unreadCount;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationScreen()),
            );
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: width * 0.11,
                height: width * 0.11,
                decoration: BoxDecoration(
                  color: AppColors.lightRed.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.primaryRed,
                  size: width * 0.055,
                ),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.012,
                      vertical: width * 0.005,
                    ),
                    constraints: BoxConstraints(
                      minWidth: width * 0.05,
                      minHeight: width * 0.05,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryRed,
                      borderRadius: BorderRadius.circular(width * 0.05),
                      border: Border.all(
                        color: AppColors.backgroundWhite,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: width * 0.026,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════
// 🩸 BLOOD TYPE CARD (Normal User Only)
// ══════════════════════════════════════════════════════
class _BloodTypeCard extends StatelessWidget {
  const _BloodTypeCard();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, child) {
        final bloodGroup = profileProvider.userData['bloodGroup'] ?? 'O+';

        return Container(
          padding: EdgeInsets.all(width * 0.04),
          decoration: BoxDecoration(
            color: AppColors.backgroundWhite,
            borderRadius: BorderRadius.circular(width * 0.035),
            border: Border.all(color: AppColors.borderGrey),
          ),
          child: Row(
            children: [
              Container(
                width: width * 0.13,
                height: width * 0.13,
                decoration: const BoxDecoration(
                  color: AppColors.lightRed,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.favorite,
                  color: AppColors.primaryRed,
                  size: width * 0.055,
                ),
              ),
              SizedBox(width: width * 0.04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bloodGroup,
                      style: TextStyle(
                        fontSize: width * 0.04,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryRed,
                      ),
                    ),
                    SizedBox(height: height * 0.004),
                    Text(
                      'Blood Type',
                      style: TextStyle(
                        fontSize: width * 0.03,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: height * 0.08,
                width: 1,
                color: AppColors.borderGrey,
              ),
              SizedBox(width: width * 0.04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Donor',
                      style: TextStyle(
                        fontSize: width * 0.04,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryRed,
                      ),
                    ),
                    SizedBox(height: height * 0.004),
                    Text(
                      'You can donate now.',
                      style: TextStyle(
                        fontSize: width * 0.03,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════
// 🎯 FEATURE CARD WIDGET
// ══════════════════════════════════════════════════════
class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(width * 0.04),
        decoration: BoxDecoration(
          color: AppColors.lightRed.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(width * 0.035),
        ),
        child: Row(
          children: [
            Container(
              width: width * 0.13,
              height: width * 0.13,
              decoration: const BoxDecoration(
                color: AppColors.backgroundWhite,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppColors.primaryRed,
                size: width * 0.06,
              ),
            ),
            SizedBox(width: width * 0.04),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: width * 0.04,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryRed,
                    ),
                  ),
                  SizedBox(height: height * 0.004),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: width * 0.03,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
// 🩸 AWARENESS CARD (Normal Users)
// ══════════════════════════════════════════════════════
class _AwarenessCard extends StatelessWidget {
  const _AwarenessCard();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Save Lives Today',
          style: TextStyle(
            fontSize: width * 0.042,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: height * 0.015),

        Container(
          width: double.infinity,
          padding: EdgeInsets.all(width * 0.05),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primaryRed, Color(0xFF9B0C13)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(width * 0.04),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryRed.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(width * 0.035),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.favorite_rounded,
                  color: Colors.white,
                  size: width * 0.09,
                ),
              ),
              SizedBox(height: height * 0.018),
              Text(
                'One Donation, Three Lives',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: width * 0.048,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: height * 0.01),
              Text(
                'Every blood donation can save up to 3 lives. Be a hero today by responding to urgent requests.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: width * 0.032,
                  height: 1.5,
                ),
              ),
              SizedBox(height: height * 0.022),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BloodRequestsScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.06,
                    vertical: height * 0.014,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(width * 0.06),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.volunteer_activism_rounded,
                        color: AppColors.primaryRed,
                        size: width * 0.045,
                      ),
                      SizedBox(width: width * 0.02),
                      Text(
                        'Donate Now',
                        style: TextStyle(
                          color: AppColors.primaryRed,
                          fontSize: width * 0.035,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: height * 0.02),

        Row(
          children: [
            Expanded(
              child: _StatInfoCard(
                icon: Icons.people_alt_rounded,
                title: '3 Lives',
                subtitle: 'Saved per\ndonation',
                width: width,
                height: height,
              ),
            ),
            SizedBox(width: width * 0.03),
            Expanded(
              child: _StatInfoCard(
                icon: Icons.access_time_rounded,
                title: '10 Mins',
                subtitle: 'Only takes\nto donate',
                width: width,
                height: height,
              ),
            ),
            SizedBox(width: width * 0.03),
            Expanded(
              child: _StatInfoCard(
                icon: Icons.volunteer_activism_rounded,
                title: 'Free',
                subtitle: 'Safe & easy\nprocess',
                width: width,
                height: height,
              ),
            ),
          ],
        ),

        SizedBox(height: height * 0.02),

        Container(
          width: double.infinity,
          padding: EdgeInsets.all(width * 0.04),
          decoration: BoxDecoration(
            color: AppColors.lightRed.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(width * 0.03),
            border: Border.all(
              color: AppColors.primaryRed.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.format_quote_rounded,
                color: AppColors.primaryRed,
                size: width * 0.06,
              ),
              SizedBox(width: width * 0.02),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'The blood you donate gives someone another chance at life.',
                      style: TextStyle(
                        fontSize: width * 0.033,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textPrimary,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: height * 0.005),
                    Text(
                      '— Patient Welfare Society',
                      style: TextStyle(
                        fontSize: width * 0.028,
                        color: AppColors.primaryRed,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Small Stat Info Card ──
class _StatInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final double width;
  final double height;

  const _StatInfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: height * 0.018,
        horizontal: width * 0.02,
      ),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(width * 0.03),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(width * 0.022),
            decoration: BoxDecoration(
              color: AppColors.lightRed,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primaryRed, size: width * 0.05),
          ),
          SizedBox(height: height * 0.01),
          Text(
            title,
            style: TextStyle(
              fontSize: width * 0.035,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryRed,
            ),
          ),
          SizedBox(height: height * 0.003),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: width * 0.025,
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
// 🚨 URGENT PATIENT CARD (Admin/Volunteer Only)
// With Call + Mark Cleared Buttons
// ══════════════════════════════════════════════════════
class _UrgentPatientCard extends StatelessWidget {
  final Map<String, dynamic> patient;
  final VoidCallback onClearTap;

  const _UrgentPatientCard({required this.patient, required this.onClearTap});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    final patientName = patient['patientName'] ?? 'Unknown';
    final bg = patient['bloodGroup'] ?? 'O+';
    final hospital = patient['hospitalName'] ?? 'N/A';
    final disease = patient['disease'] ?? 'N/A';
    final gender = patient['gender'] ?? 'N/A';
    final location = patient['location'] ?? 'N/A';
    final units = patient['units'] ?? '1 Unit';
    final contactPhone = patient['contactPhone']?.toString() ?? '';
    final requesterName = patient['requesterName'] ?? 'User';
    final bool hasPhone = contactPhone.isNotEmpty;

    return Container(
      padding: EdgeInsets.all(width * 0.035),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(width * 0.03),
        border: Border.all(
          color: AppColors.primaryRed.withValues(alpha: 0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Patient Icon + Name + Blood Group
          Row(
            children: [
              Container(
                width: width * 0.11,
                height: width * 0.11,
                decoration: const BoxDecoration(
                  color: AppColors.lightRed,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: AppColors.primaryRed,
                  size: width * 0.06,
                ),
              ),
              SizedBox(width: width * 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patientName,
                      style: TextStyle(
                        fontSize: width * 0.04,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: height * 0.003),
                    Text(
                      '$gender • $disease',
                      style: TextStyle(
                        fontSize: width * 0.028,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.03,
                  vertical: height * 0.005,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryRed,
                  borderRadius: BorderRadius.circular(width * 0.015),
                ),
                child: Text(
                  bg,
                  style: TextStyle(
                    fontSize: width * 0.032,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: height * 0.012),

          // Details Container
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(width * 0.03),
            decoration: BoxDecoration(
              color: AppColors.primaryRed.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(width * 0.02),
              border: Border.all(
                color: AppColors.primaryRed.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.medical_services_rounded,
                      size: width * 0.038,
                      color: AppColors.primaryRed,
                    ),
                    SizedBox(width: width * 0.015),
                    Text(
                      'Patient Details',
                      style: TextStyle(
                        fontSize: width * 0.03,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryRed,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.02,
                        vertical: height * 0.002,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryRed,
                        borderRadius: BorderRadius.circular(width * 0.01),
                      ),
                      child: Text(
                        'URGENT',
                        style: TextStyle(
                          fontSize: width * 0.024,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: height * 0.01),
                _detailRow(
                  Icons.local_hospital_rounded,
                  'Hospital',
                  hospital,
                  width,
                  height,
                ),
                _detailRow(
                  Icons.location_on_rounded,
                  'Location',
                  location,
                  width,
                  height,
                ),
                _detailRow(
                  Icons.water_drop_rounded,
                  'Units',
                  units,
                  width,
                  height,
                ),
                if (contactPhone.isNotEmpty)
                  _detailRow(
                    Icons.phone_rounded,
                    'Contact',
                    contactPhone,
                    width,
                    height,
                  ),
                _detailRow(
                  Icons.person_outline_rounded,
                  'Added By',
                  requesterName,
                  width,
                  height,
                ),
              ],
            ),
          ),

          // ✅ Action Buttons Row: Call + Mark Cleared
          SizedBox(height: height * 0.012),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Call Button
              if (hasPhone)
                GestureDetector(
                  onTap: () => UrlHelper.makePhoneCall(context, contactPhone),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.03,
                      vertical: height * 0.007,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightRed,
                      borderRadius: BorderRadius.circular(width * 0.02),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.phone_rounded,
                          size: width * 0.035,
                          color: AppColors.primaryRed,
                        ),
                        SizedBox(width: width * 0.01),
                        Text(
                          'Call',
                          style: TextStyle(
                            fontSize: width * 0.028,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (hasPhone) SizedBox(width: width * 0.02),

              // ✅ Mark as Cleared Button
              GestureDetector(
                onTap: onClearTap,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.03,
                    vertical: height * 0.007,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(width * 0.02),
                    border: Border.all(
                      color: Colors.green.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: width * 0.035,
                        color: Colors.green,
                      ),
                      SizedBox(width: width * 0.01),
                      Text(
                        'Mark Cleared',
                        style: TextStyle(
                          fontSize: width * 0.028,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String value,
    double width,
    double height,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: height * 0.006),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: width * 0.036, color: AppColors.textSecondary),
          SizedBox(width: width * 0.02),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: width * 0.03,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: width * 0.03,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
