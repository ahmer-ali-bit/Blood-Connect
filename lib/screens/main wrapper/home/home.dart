import 'dart:convert';

import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/home/banner_provider.dart';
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
    return ChangeNotifierProvider(
      create: (_) => BannerProvider(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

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
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryNavy,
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
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryNavy,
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

              SizedBox(height: height * 0.02),

              // ══════════════════════════════════════════════════════
              // 🖼️ EVENT BANNER CARD (New Feature)
              // ══════════════════════════════════════════════════════
              const _EventBannerCard(),

              SizedBox(height: height * 0.02),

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

                      // ✅ Urgent Patient Requests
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

                          final urgentPatients = patientProvider.pendingRequests
                              .where((r) => r['isUrgent'] == true)
                              .take(5)
                              .toList();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                          color: AppColors.primaryNavy,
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

                              if (urgentPatients.isEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(width * 0.06),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightRed.withValues(
                                      alpha: 0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      width * 0.03,
                                    ),
                                    border: Border.all(
                                      color: AppColors.primaryRed.withValues(
                                        alpha: 0.15,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.check_circle_outline_rounded,
                                        size: width * 0.1,
                                        color: AppColors.primaryRed.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                      SizedBox(height: height * 0.012),
                                      Text(
                                        'All Clear!',
                                        style: TextStyle(
                                          fontSize: width * 0.038,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: height * 0.004),
                                      Text(
                                        'No urgent patient requests right now.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: width * 0.03,
                                          color: AppColors.textSecondary,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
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
// 🖼️ EVENT BANNER CARD
// ══════════════════════════════════════════════════════
class _EventBannerCard extends StatelessWidget {
  const _EventBannerCard();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    return Consumer2<BannerProvider, ProfileProvider>(
      builder: (context, bannerProvider, profileProvider, _) {
        final role = profileProvider.userData['role'] ?? 'user';
        final isAdmin = AuthServices.isAdminOrVolunteer(role);
        final hasBanner = bannerProvider.hasBanner;
        final isUploading = bannerProvider.isUploading;
        final isLoading = bannerProvider.isLoading;

        // ──────────────────────────────────────────────
        // NORMAL USER RULES:
        // - Loading: kuch mat dikhao (no stuck spinner)
        // - No banner: card bilkul hide
        // - Has banner: image dikhao
        // ──────────────────────────────────────────────
        if (!isAdmin) {
          if (isLoading || !hasBanner) {
            return const SizedBox.shrink(); // ✅ hide completely
          }
          // Banner available → show image only
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bannerTitle(width),
              SizedBox(height: height * 0.012),
              _BannerImageContainer(
                base64: bannerProvider.bannerBase64!,
                isUploading: false,
              ),
            ],
          );
        }

        // ──────────────────────────────────────────────
        // ADMIN / VOLUNTEER RULES:
        // - Loading: chota placeholder
        // - No banner: dashed "Add Event Banner"
        // - Has banner: image + Edit/Remove
        // ──────────────────────────────────────────────
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _bannerTitle(width),
                if (!isLoading)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _BannerActionChip(
                        icon: hasBanner
                            ? Icons.edit_rounded
                            : Icons.add_photo_alternate_rounded,
                        label: hasBanner ? 'Edit' : 'Add',
                        color: AppColors.primaryNavy,
                        bgColor: AppColors.lightNavy,
                        isLoading: isUploading,
                        onTap: isUploading
                            ? null
                            : () => bannerProvider.pickAndUploadBanner(context),
                      ),
                      if (hasBanner) ...[
                        SizedBox(width: width * 0.02),
                        _BannerActionChip(
                          icon: Icons.delete_outline_rounded,
                          label: 'Remove',
                          color: AppColors.primaryRed,
                          bgColor: AppColors.lightRed,
                          isLoading: isUploading,
                          onTap: isUploading
                              ? null
                              : () => _confirmRemove(context, bannerProvider),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
            SizedBox(height: height * 0.012),

            // Loading (admin only — short)
            if (isLoading)
              Container(
                width: double.infinity,
                height: height * 0.16,
                decoration: BoxDecoration(
                  color: AppColors.backgroundWhite,
                  borderRadius: BorderRadius.circular(width * 0.04),
                  border: Border.all(color: AppColors.borderGrey),
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryRed,
                    strokeWidth: 2.5,
                  ),
                ),
              )
            else if (hasBanner)
              _BannerImageContainer(
                base64: bannerProvider.bannerBase64!,
                isUploading: isUploading,
              )
            else
              _AdminEmptyBanner(
                isUploading: isUploading,
                onTap: () => bannerProvider.pickAndUploadBanner(context),
              ),
          ],
        );
      },
    );
  }

  Widget _bannerTitle(double width) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(width * 0.015),
          decoration: BoxDecoration(
            color: AppColors.lightRed,
            borderRadius: BorderRadius.circular(width * 0.015),
          ),
          child: Icon(
            Icons.campaign_rounded,
            color: AppColors.primaryRed,
            size: width * 0.04,
          ),
        ),
        SizedBox(width: width * 0.02),
        Text(
          'Events & Campaigns',
          style: TextStyle(
            fontSize: width * 0.038,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryNavy,
          ),
        ),
      ],
    );
  }

  void _confirmRemove(BuildContext context, BannerProvider provider) {
    final width = Responsive.mobileSize(context).width;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(width * 0.04),
        ),
        title: Text(
          'Remove Banner?',
          style: TextStyle(
            color: AppColors.primaryNavy,
            fontWeight: FontWeight.bold,
            fontSize: width * 0.045,
          ),
        ),
        content: Text(
          'This event image will be removed for all users.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: width * 0.035,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              provider.removeBanner(context);
            },
            child: Text(
              'Remove',
              style: TextStyle(
                color: AppColors.primaryRed,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final bool isLoading;
  final VoidCallback? onTap;

  const _BannerActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = Responsive.mobileSize(context).width;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(width * 0.02),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(width * 0.02),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.025,
            vertical: width * 0.015,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading)
                SizedBox(
                  width: width * 0.035,
                  height: width * 0.035,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                  ),
                )
              else
                Icon(icon, size: width * 0.035, color: color),
              SizedBox(width: width * 0.01),
              Text(
                label,
                style: TextStyle(
                  fontSize: width * 0.028,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannerImageContainer extends StatelessWidget {
  final String base64;
  final bool isUploading;

  const _BannerImageContainer({
    required this.base64,
    required this.isUploading,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    ImageProvider? imageProvider;
    try {
      imageProvider = MemoryImage(base64Decode(base64));
    } catch (_) {
      imageProvider = null;
    }

    return Container(
      width: double.infinity,
      height: height * 0.2,
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(width * 0.04),
        border: Border.all(color: AppColors.borderGrey.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryNavy.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(width * 0.04),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageProvider != null)
              Image(
                image: imageProvider,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _errorPlaceholder(width),
              )
            else
              _errorPlaceholder(width),

            // Soft bottom gradient for polish
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: height * 0.06,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.primaryNavy.withValues(alpha: 0.45),
                    ],
                  ),
                ),
              ),
            ),

            // Uploading overlay
            if (isUploading)
              Container(
                color: Colors.black.withValues(alpha: 0.35),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _errorPlaceholder(double width) {
    return Container(
      color: AppColors.lightNavy,
      child: Center(
        child: Icon(
          Icons.broken_image_rounded,
          color: AppColors.primaryNavy.withValues(alpha: 0.4),
          size: width * 0.1,
        ),
      ),
    );
  }
}

class _AdminEmptyBanner extends StatelessWidget {
  final bool isUploading;
  final VoidCallback onTap;

  const _AdminEmptyBanner({required this.isUploading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isUploading ? null : onTap,
        borderRadius: BorderRadius.circular(width * 0.04),
        child: Container(
          width: double.infinity,
          height: height * 0.18,
          decoration: BoxDecoration(
            color: AppColors.backgroundWhite,
            borderRadius: BorderRadius.circular(width * 0.04),
            border: Border.all(
              color: AppColors.primaryNavy.withValues(alpha: 0.25),
              width: 1.5,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryNavy.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: CustomPaint(
            painter: _DashedBorderPainter(
              color: AppColors.primaryNavy.withValues(alpha: 0.3),
              radius: width * 0.04,
            ),
            child: Center(
              child: isUploading
                  ? const CircularProgressIndicator(
                      color: AppColors.primaryRed,
                      strokeWidth: 2.5,
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.all(width * 0.03),
                          decoration: BoxDecoration(
                            color: AppColors.lightRed,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add_photo_alternate_rounded,
                            color: AppColors.primaryRed,
                            size: width * 0.07,
                          ),
                        ),
                        SizedBox(height: height * 0.012),
                        Text(
                          'Add Event Banner',
                          style: TextStyle(
                            fontSize: width * 0.036,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                        SizedBox(height: height * 0.004),
                        Text(
                          'Upload campaign / blood camp poster',
                          style: TextStyle(
                            fontSize: width * 0.028,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft dashed border for empty admin upload state
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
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
                  Icons.favorite_rounded,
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
                        color: AppColors.primaryNavy,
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
                        color: AppColors.primaryNavy,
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
          color: AppColors.backgroundWhite,
          borderRadius: BorderRadius.circular(width * 0.035),
          border: Border.all(color: AppColors.borderGrey, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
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
                      color: AppColors.primaryNavy,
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
            color: AppColors.primaryNavy,
          ),
        ),
        SizedBox(height: height * 0.015),

        Container(
          width: double.infinity,
          padding: EdgeInsets.all(width * 0.05),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primaryRed, AppColors.darkRed],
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
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryRed.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(width * 0.022),
            decoration: const BoxDecoration(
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
              color: AppColors.primaryNavy,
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
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryRed.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                        color: AppColors.primaryNavy,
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

          SizedBox(height: height * 0.012),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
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
              GestureDetector(
                onTap: onClearTap,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.03,
                    vertical: height * 0.007,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(width * 0.02),
                    border: Border.all(
                      color: AppColors.successGreen.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: width * 0.035,
                        color: AppColors.successGreen,
                      ),
                      SizedBox(width: width * 0.01),
                      Text(
                        'Mark Cleared',
                        style: TextStyle(
                          fontSize: width * 0.028,
                          fontWeight: FontWeight.bold,
                          color: AppColors.successGreen,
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
