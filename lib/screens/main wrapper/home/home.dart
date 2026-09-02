import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/main%20wrapper/main_wrapper_provider.dart';
import 'package:blood_connect/providers/profile/notification_provider.dart';
import 'package:blood_connect/providers/profile/profile_provider.dart';
import 'package:blood_connect/providers/request/others_requests_provider.dart';
import 'package:blood_connect/screens/main%20wrapper/blood%20requests/create_request.dart';
import 'package:blood_connect/screens/main%20wrapper/home/notification.dart';
import 'package:blood_connect/screens/main%20wrapper/profile/donor_profile.dart';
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

              // ── Header ──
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
                      // 🟢 REAL Notification Icon (Live Firestore)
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

              // ── Greeting ──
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

              // ── Blood Type Card ──
              const _BloodTypeCard(),

              SizedBox(height: height * 0.02),

              // ── Find Donors ──
              _FeatureCard(
                icon: Icons.search_rounded,
                title: 'Find Donors',
                subtitle: 'Search Blood Donors',
                onTap: () {
                  context.read<MainWrapperProvider>().changeTab(1);
                },
              ),

              SizedBox(height: height * 0.015),

              // ── Request Blood ──
              _FeatureCard(
                icon: Icons.bloodtype_outlined,
                title: 'Request Blood',
                subtitle: 'Request Blood Near You',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CreateRequestScreen(),
                    ),
                  );
                },
              ),

              SizedBox(height: height * 0.03),

              // ── Urgent Requests Header ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Urgent Requests',
                    style: TextStyle(
                      fontSize: width * 0.042,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      context.read<MainWrapperProvider>().changeTab(1);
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

              // 🟢 LIVE URGENT REQUESTS
              Consumer<OthersRequestsProvider>(
                builder: (context, requestsProvider, child) {
                  if (requestsProvider.isLoading) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: height * 0.03),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryRed,
                        ),
                      ),
                    );
                  }

                  final urgentList = requestsProvider.urgentPreview;

                  if (urgentList.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(width * 0.04),
                      decoration: BoxDecoration(
                        color: AppColors.lightRed.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(width * 0.03),
                      ),
                      child: Text(
                        'No urgent requests from others right now.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: width * 0.033,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: urgentList.map((req) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: height * 0.012),
                        child: _UrgentRequestCardWithProfile(
                          req: req,
                          subtitle: requestsProvider.formatSubtitle(req),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),

              SizedBox(height: height * 0.02),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// 🟢 REAL NOTIFICATION ICON (Live Firebase)
// ─────────────────────────────────────────────
class _NotificationIcon extends StatelessWidget {
  const _NotificationIcon();

  @override
  Widget build(BuildContext context) {
    final width = Responsive.mobileSize(context).width;

    // 🟢 Global singleton se live listen karega
    final notifications = NotificationProvider.instance;

    return AnimatedBuilder(
      animation: notifications,
      builder: (context, _) {
        final unreadCount = notifications.unreadCount; // 🟢 REAL COUNT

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
              // Bell icon container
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

              // 🔴 Badge — only when real unread > 0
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

// ─────────────────────────────────────────────
// Blood Type Card
// ─────────────────────────────────────────────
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

// ─────────────────────────────────────────────
// Feature Card
// ─────────────────────────────────────────────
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
            Column(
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
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Urgent Card With Profile Loader
// ─────────────────────────────────────────────
class _UrgentRequestCardWithProfile extends StatefulWidget {
  final Map<String, dynamic> req;
  final String subtitle;

  const _UrgentRequestCardWithProfile({
    required this.req,
    required this.subtitle,
  });

  @override
  State<_UrgentRequestCardWithProfile> createState() =>
      _UrgentRequestCardWithProfileState();
}

class _UrgentRequestCardWithProfileState
    extends State<_UrgentRequestCardWithProfile> {
  Map<String, String>? _donorMap;
  bool _loadingProfile = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void didUpdateWidget(covariant _UrgentRequestCardWithProfile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldId = oldWidget.req['requesterId']?.toString();
    final newId = widget.req['requesterId']?.toString();
    if (oldId != newId) _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loadingProfile = true);

    final req = widget.req;
    final phone = req['requesterPhone']?.toString().trim() ?? '';
    final requesterId = req['requesterId']?.toString() ?? '';

    Map<String, String> map = {
      'id': requesterId,
      'name': req['requesterName']?.toString() ?? 'Donor',
      'bloodGroup': req['bloodGroup']?.toString() ?? 'O+',
      'phone': phone,
      'email': '',
      'age': '',
      'gender': '',
      'lastDonation': '',
      'totalDonations': '',
      'donorSince': '',
      'location':
          req['location']?.toString() ?? req['hospitalName']?.toString() ?? '',
      'hospitalName': req['hospitalName']?.toString() ?? '',
      'image': '',
      'units': req['units']?.toString() ?? '',
      'note': req['note']?.toString() ?? '',
    };

    if (requesterId.isNotEmpty) {
      try {
        final data = await AuthServices.getUserData(requesterId);
        if (data != null) {
          map = {
            'id': requesterId,
            'name': data['name']?.toString() ?? map['name']!,
            'email': data['email']?.toString() ?? '',
            'phone': (data['phone']?.toString().trim().isNotEmpty == true)
                ? data['phone'].toString()
                : map['phone']!,
            'bloodGroup': data['bloodGroup']?.toString() ?? map['bloodGroup']!,
            'location': data['location']?.toString() ?? map['location']!,
            'age': data['age']?.toString() ?? '',
            'gender': data['gender']?.toString() ?? '',
            'lastDonation': data['lastDonation']?.toString() ?? '',
            'totalDonations': data['totalDonations']?.toString() ?? '',
            'donorSince': data['donorSince']?.toString() ?? '',
            'image': data['image']?.toString() ?? '',
            'hospitalName': map['hospitalName'] ?? '',
            'units': map['units'] ?? '',
            'note': map['note'] ?? '',
          };
        }
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _donorMap = map;
      _loadingProfile = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final req = widget.req;
    final phone =
        (_donorMap?['phone'] ?? req['requesterPhone']?.toString() ?? '').trim();
    final name =
        _donorMap?['name'] ?? req['requesterName']?.toString() ?? 'Donor';
    final imageStr = _donorMap?['image'] ?? '';

    return _UrgentCardUI(
      bloodGroup: req['bloodGroup']?.toString() ?? 'O+',
      hospital: req['hospitalName']?.toString() ?? 'Hospital',
      distance: widget.subtitle,
      requester: name,
      phone: phone,
      imageStr: imageStr,
      isImageLoading: _loadingProfile && imageStr.isEmpty,
      onCallTap: () => UrlHelper.makePhoneCall(context, phone),
      onTap: () {
        if (_donorMap != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DonorProfileScreen(donor: _donorMap!),
            ),
          );
        }
      },
    );
  }
}

// ─────────────────────────────────────────────
// Urgent Card UI
// ─────────────────────────────────────────────
class _UrgentCardUI extends StatelessWidget {
  final String bloodGroup;
  final String hospital;
  final String distance;
  final String requester;
  final String phone;
  final String imageStr;
  final bool isImageLoading;
  final VoidCallback onTap;
  final VoidCallback onCallTap;

  const _UrgentCardUI({
    required this.bloodGroup,
    required this.hospital,
    required this.distance,
    required this.requester,
    required this.phone,
    required this.imageStr,
    required this.isImageLoading,
    required this.onTap,
    required this.onCallTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;
    final bool hasPhone = phone.trim().isNotEmpty;

    final imageProvider = ProfileImageHelper.resolve(savedImage: imageStr);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(width * 0.03),
        child: Container(
          padding: EdgeInsets.all(width * 0.035),
          decoration: BoxDecoration(
            color: AppColors.backgroundWhite,
            borderRadius: BorderRadius.circular(width * 0.03),
            border: Border.all(color: AppColors.borderGrey),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: width * 0.06,
                backgroundColor: AppColors.lightRed,
                backgroundImage: imageProvider,
                child: imageProvider == null
                    ? (isImageLoading
                          ? SizedBox(
                              width: width * 0.05,
                              height: width * 0.05,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primaryRed,
                              ),
                            )
                          : Icon(
                              Icons.person_rounded,
                              color: AppColors.primaryRed,
                              size: width * 0.07,
                            ))
                    : null,
              ),
              SizedBox(width: width * 0.035),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$bloodGroup Blood Required',
                      style: TextStyle(
                        fontSize: width * 0.036,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: height * 0.003),
                    Text(
                      hospital,
                      style: TextStyle(
                        fontSize: width * 0.031,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: height * 0.003),
                    Text(
                      requester.isNotEmpty
                          ? '$requester · $distance'
                          : distance,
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.025,
                      vertical: height * 0.005,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.urgentBg,
                      borderRadius: BorderRadius.circular(width * 0.015),
                    ),
                    child: Text(
                      'Urgent',
                      style: TextStyle(
                        fontSize: width * 0.028,
                        fontWeight: FontWeight.bold,
                        color: AppColors.urgentText,
                      ),
                    ),
                  ),
                  SizedBox(height: height * 0.01),
                  GestureDetector(
                    onTap: () {
                      if (hasPhone) {
                        onCallTap();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Phone number not available'),
                            backgroundColor: Colors.orange,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.all(width * 0.02),
                      decoration: BoxDecoration(
                        color: hasPhone
                            ? AppColors.backgroundWhite
                            : AppColors.borderGrey.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.phone_rounded,
                        size: width * 0.045,
                        color: hasPhone
                            ? AppColors.primaryRed
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
