import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/request/others_requests_provider.dart';
import 'package:blood_connect/screens/main%20wrapper/profile/donor_profile.dart';
import 'package:blood_connect/services/auth_services.dart';
import 'package:blood_connect/utils/profile_image_helper.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/utils/url_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FindDonorsScreen extends StatelessWidget {
  const FindDonorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _FindDonorsView();
  }
}

class _FindDonorsView extends StatelessWidget {
  const _FindDonorsView();

  /// Request + optional full user profile (with image)
  static Future<Map<String, String>> buildDonorMap(
    Map<String, dynamic> req,
  ) async {
    final phone = req['requesterPhone']?.toString().trim() ?? '';
    final requesterId = req['requesterId']?.toString() ?? '';

    Map<String, String> donorMap = {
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
          donorMap = {
            'id': requesterId,
            'name': data['name']?.toString() ?? donorMap['name']!,
            'email': data['email']?.toString() ?? '',
            'phone': (data['phone']?.toString().trim().isNotEmpty == true)
                ? data['phone'].toString()
                : donorMap['phone']!,
            'bloodGroup':
                data['bloodGroup']?.toString() ?? donorMap['bloodGroup']!,
            'location': data['location']?.toString() ?? donorMap['location']!,
            'age': data['age']?.toString() ?? '',
            'gender': data['gender']?.toString() ?? '',
            'lastDonation': data['lastDonation']?.toString() ?? '',
            'totalDonations': data['totalDonations']?.toString() ?? '',
            'donorSince': data['donorSince']?.toString() ?? '',
            // 🟢 REAL PROFILE PICTURE (Base64 / URL)
            'image': data['image']?.toString() ?? '',
            'hospitalName': donorMap['hospitalName'] ?? '',
            'units': donorMap['units'] ?? '',
            'note': donorMap['note'] ?? '',
          };
        }
      } catch (_) {}
    }

    return donorMap;
  }

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.watch<OthersRequestsProvider>();
    final list = provider.filteredRequests;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: height * 0.018),
              Text(
                'Find Donors',
                style: TextStyle(
                  fontSize: width * 0.055,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: height * 0.008),
              Text(
                'Help others — open blood requests near you',
                style: TextStyle(fontSize: width * 0.033, color: AppColors.textSecondary),
              ),
              SizedBox(height: height * 0.02),

              Row(
                children: [
                  _Chip(
                    label: 'All',
                    selected: provider.selectedTab == OthersRequestTab.all,
                    onTap: () => provider.changeTab(OthersRequestTab.all),
                  ),
                  SizedBox(width: width * 0.02),
                  _Chip(
                    label: 'Urgent',
                    selected: provider.selectedTab == OthersRequestTab.urgent,
                    onTap: () => provider.changeTab(OthersRequestTab.urgent),
                  ),
                  SizedBox(width: width * 0.02),
                  _Chip(
                    label: 'Normal',
                    selected: provider.selectedTab == OthersRequestTab.normal,
                    onTap: () => provider.changeTab(OthersRequestTab.normal),
                  ),
                ],
              ),

              SizedBox(height: height * 0.02),

              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryRed,
                        ),
                      )
                    : provider.error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              provider.error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red),
                            ),
                            SizedBox(height: height * 0.015),
                            TextButton(
                              onPressed: () => context
                                  .read<OthersRequestsProvider>()
                                  .retry(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : list.isEmpty
                    ? const Center(
                        child: Text(
                          'No requests from other users yet.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: list.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(height: height * 0.012),
                        itemBuilder: (context, index) {
                          final req = list[index];
                          return _RequestCardWithProfile(
                            req: req,
                            subtitle: provider.formatSubtitle(req),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Card that loads requester profile image
// ─────────────────────────────────────────────
class _RequestCardWithProfile extends StatefulWidget {
  final Map<String, dynamic> req;
  final String subtitle;

  const _RequestCardWithProfile({required this.req, required this.subtitle});

  @override
  State<_RequestCardWithProfile> createState() =>
      _RequestCardWithProfileState();
}

class _RequestCardWithProfileState extends State<_RequestCardWithProfile> {
  Map<String, String>? _donorMap;
  bool _loadingProfile = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _RequestCardWithProfile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldId = oldWidget.req['requesterId']?.toString();
    final newId = widget.req['requesterId']?.toString();
    if (oldId != newId) _load();
  }

  Future<void> _load() async {
    setState(() => _loadingProfile = true);
    final map = await _FindDonorsView.buildDonorMap(widget.req);
    if (!mounted) return;
    setState(() {
      _donorMap = map;
      _loadingProfile = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final req = widget.req;
    final isUrgent = req['isUrgent'] == true;
    final phone =
        (_donorMap?['phone'] ?? req['requesterPhone']?.toString() ?? '').trim();
    final name =
        _donorMap?['name'] ?? req['requesterName']?.toString() ?? 'Donor';
    final imageStr = _donorMap?['image'] ?? '';

    return _RequestCard(
      bloodGroup: req['bloodGroup']?.toString() ?? 'O+',
      hospital: req['hospitalName']?.toString() ?? 'Hospital',
      subtitle: widget.subtitle,
      requester: name,
      isUrgent: isUrgent,
      phone: phone,
      imageStr: imageStr,
      isImageLoading: _loadingProfile && imageStr.isEmpty,
      onCallTap: () => UrlHelper.makePhoneCall(context, phone),
      onTap: () async {
        final map = _donorMap ?? await _FindDonorsView.buildDonorMap(req);
        if (!context.mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DonorProfileScreen(donor: map)),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.selected,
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
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.035,
          vertical: height * 0.01,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryRed : AppColors.backgroundWhite,
          borderRadius: BorderRadius.circular(width * 0.05),
          border: Border.all(
            color: selected ? AppColors.primaryRed : AppColors.borderGrey,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: width * 0.033,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
class _RequestCard extends StatelessWidget {
  final String bloodGroup;
  final String hospital;
  final String subtitle;
  final String requester;
  final bool isUrgent;
  final String phone;
  final String imageStr;
  final bool isImageLoading;
  final VoidCallback onCallTap;
  final VoidCallback onTap;

  const _RequestCard({
    required this.bloodGroup,
    required this.hospital,
    required this.subtitle,
    required this.requester,
    required this.isUrgent,
    required this.phone,
    required this.imageStr,
    required this.onCallTap,
    required this.onTap,
    this.isImageLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;
    final bool hasPhone = phone.isNotEmpty;

    // 🟢 Other user's profile picture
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
              // 🟢 AVATAR (not water drop only)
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
              SizedBox(width: width * 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$bloodGroup Blood Required',
                      style: TextStyle(
                        fontSize: width * 0.038,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: height * 0.003),
                    Text(
                      hospital,
                      style: TextStyle(
                        fontSize: width * 0.033,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: height * 0.003),
                    Text(
                      requester.isNotEmpty
                          ? '$requester · $subtitle'
                          : subtitle,
                      style: TextStyle(
                        fontSize: width * 0.03,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.025,
                      vertical: height * 0.005,
                    ),
                    decoration: BoxDecoration(
                      color: isUrgent
                          ? AppColors.urgentBg
                          : AppColors.availableBg,
                      borderRadius: BorderRadius.circular(width * 0.015),
                    ),
                    child: Text(
                      isUrgent ? 'Urgent' : 'Normal',
                      style: TextStyle(
                        fontSize: width * 0.028,
                        fontWeight: FontWeight.bold,
                        color: isUrgent
                            ? AppColors.urgentText
                            : AppColors.availableText,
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
                      padding: EdgeInsets.all(width * 0.025),
                      decoration: BoxDecoration(
                        color: hasPhone
                            ? AppColors.lightRed
                            : AppColors.borderGrey.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.phone_rounded,
                        size: width * 0.05,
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
