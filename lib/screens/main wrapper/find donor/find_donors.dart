import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/find%20donors/find_donors_provider.dart';
import 'package:blood_connect/screens/main%20wrapper/profile/donor_profile.dart';
import 'package:blood_connect/services/patient_service.dart';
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

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.watch<DonorsProvider>();

    return Scaffold(
      backgroundColor: AppColors.backgroundOffWhite,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: height * 0.015),

              // Header
              Text(
                'Find Donors',
                style: TextStyle(
                  fontSize: width * 0.055,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryNavy,
                ),
              ),
              SizedBox(height: height * 0.005),
              Text(
                provider.canSeeFullDetails
                    ? 'Full donor directory — Admin/Volunteer Access'
                    : 'Available blood donors near you',
                style: TextStyle(
                  fontSize: width * 0.032,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: height * 0.015),

              // ✅ Admin: Total Count Badge
              if (provider.canSeeFullDetails)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.035,
                    vertical: height * 0.012,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightRed,
                    borderRadius: BorderRadius.circular(width * 0.02),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.opacity_rounded,
                        color: AppColors.primaryRed,
                        size: width * 0.05,
                      ),
                      SizedBox(width: width * 0.02),
                      Text(
                        'Total Donor Requests: ${provider.totalCount}',
                        style: TextStyle(
                          fontSize: width * 0.035,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryRed,
                        ),
                      ),
                    ],
                  ),
                ),

              if (provider.canSeeFullDetails) SizedBox(height: height * 0.015),

              // ✅ Admin: Pending / Donated Tabs
              if (provider.canSeeFullDetails)
                Row(
                  children: [
                    Expanded(
                      child: _TabButton(
                        label: 'Pending',
                        count: provider.pendingCount,
                        isSelected: provider.selectedTab == DonorTab.pending,
                        color: AppColors.warningOrange,
                        onTap: () => provider.changeTab(DonorTab.pending),
                        width: width,
                        height: height,
                      ),
                    ),
                    SizedBox(width: width * 0.025),
                    Expanded(
                      child: _TabButton(
                        label: 'Donated',
                        count: provider.donatedCount,
                        isSelected: provider.selectedTab == DonorTab.donated,
                        color: AppColors.successGreen,
                        onTap: () => provider.changeTab(DonorTab.donated),
                        width: width,
                        height: height,
                      ),
                    ),
                  ],
                ),

              if (provider.canSeeFullDetails) SizedBox(height: height * 0.015),

              // Search Bar
              if (provider.canSeeFullDetails) ...[
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(width * 0.03),
                    border: Border.all(color: AppColors.borderGrey),
                  ),
                  child: TextField(
                    onChanged: (value) {
                      context.read<DonorsProvider>().updateSearch(value);
                    },
                    style: TextStyle(fontSize: width * 0.035),
                    decoration: InputDecoration(
                      hintText: 'Search by name, blood group, city...',
                      hintStyle: TextStyle(
                        fontSize: width * 0.032,
                        color: AppColors.textSecondary,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppColors.primaryRed,
                        size: width * 0.055,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: height * 0.015,
                        horizontal: width * 0.03,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: height * 0.015),
              ],

              // Blood Group Filter Chips
              SizedBox(
                height: height * 0.045,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: provider.bloodGroups.length,
                  separatorBuilder: (_, _) => SizedBox(width: width * 0.02),
                  itemBuilder: (context, index) {
                    final group = provider.bloodGroups[index];
                    final selected = provider.selectedBloodGroup == group;
                    return GestureDetector(
                      onTap: () => provider.selectBloodGroup(group),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: width * 0.04,
                          vertical: height * 0.008,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primaryRed
                              : AppColors.backgroundWhite,
                          borderRadius: BorderRadius.circular(width * 0.05),
                          border: Border.all(
                            color: selected
                                ? AppColors.primaryRed
                                : AppColors.borderGrey,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            group,
                            style: TextStyle(
                              fontSize: width * 0.032,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: height * 0.015),

              Expanded(
                child: !provider.isRoleLoaded || provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryRed,
                        ),
                      )
                    : provider.error != null
                    ? Center(
                        child: Text(
                          provider.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : provider.canSeeFullDetails
                    ? _buildAdminDonorList(context, provider, width, height)
                    : _buildNormalUserSummary(context, provider, width, height),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNormalUserSummary(
    BuildContext context,
    DonorsProvider provider,
    double width,
    double height,
  ) {
    final summary = provider.donorSummary;

    if (summary.isEmpty) {
      return ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          const _PatientCountCard(),
          SizedBox(height: height * 0.03),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(width * 0.04),
                  decoration: BoxDecoration(
                    color: AppColors.lightRed.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.bloodtype_rounded,
                    size: width * 0.1,
                    color: AppColors.primaryRed.withValues(alpha: 0.4),
                  ),
                ),
                SizedBox(height: height * 0.015),
                Text(
                  'No donors available',
                  style: TextStyle(
                    fontSize: width * 0.04,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.005),
                Text(
                  'No donors available at the moment.',
                  style: TextStyle(
                    fontSize: width * 0.03,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: summary.length + 1,
      separatorBuilder: (_, _) => SizedBox(height: height * 0.012),
      itemBuilder: (context, index) {
        if (index == 0) return const _PatientCountCard();
        final item = summary[index - 1];
        return _SummaryCard(
          bloodGroup: item['bloodGroup'] ?? '',
          count: item['count'] ?? 0,
          isTotal: item['isTotal'] ?? false,
          width: width,
          height: height,
        );
      },
    );
  }

  Widget _buildAdminDonorList(
    BuildContext context,
    DonorsProvider provider,
    double width,
    double height,
  ) {
    final donors = provider.donors;
    final isPending = provider.selectedTab == DonorTab.pending;

    if (donors.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(width * 0.04),
              decoration: BoxDecoration(
                color: AppColors.lightRed.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isPending
                    ? Icons.hourglass_empty_rounded
                    : Icons.check_circle_outline_rounded,
                size: width * 0.1,
                color: AppColors.primaryRed.withValues(alpha: 0.4),
              ),
            ),
            SizedBox(height: height * 0.015),
            Text(
              provider.searchQuery.isNotEmpty
                  ? 'No results found'
                  : isPending
                  ? 'No pending requests'
                  : 'No donated requests',
              style: TextStyle(
                fontSize: width * 0.04,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: height * 0.005),
            Text(
              provider.searchQuery.isNotEmpty
                  ? 'Try a different search term'
                  : isPending
                  ? 'All requests have been fulfilled.'
                  : 'Completed requests will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: width * 0.03,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: donors.length,
      separatorBuilder: (_, _) => SizedBox(height: height * 0.012),
      itemBuilder: (context, index) {
        final donor = donors[index];
        return _AdminDonorCard(
          donor: donor,
          width: width,
          height: height,
          isPending: isPending,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DonorProfileScreen(donor: donor),
              ),
            );
          },
          onMarkDonatedTap: () {
            final requestId = donor['requestId'] ?? '';
            if (requestId.isNotEmpty) {
              context.read<DonorsProvider>().markAsDonated(context, requestId);
            }
          },
        );
      },
    );
  }
}

// ══════════════════════════════════════════════
// 🔘 TAB BUTTON WIDGET (Same as Patient Screen)
// ══════════════════════════════════════════════
class _TabButton extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;
  final double width;
  final double height;

  const _TabButton({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.color,
    required this.onTap,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: height * 0.012),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.1)
              : AppColors.backgroundWhite,
          borderRadius: BorderRadius.circular(width * 0.025),
          border: Border.all(
            color: isSelected ? color : AppColors.borderGrey,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: width * 0.033,
                fontWeight: FontWeight.bold,
                color: isSelected ? color : AppColors.textSecondary,
              ),
            ),
            SizedBox(width: width * 0.015),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.02,
                vertical: height * 0.002,
              ),
              decoration: BoxDecoration(
                color: isSelected ? color : AppColors.borderGrey,
                borderRadius: BorderRadius.circular(width * 0.02),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: width * 0.028,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Patient Count Card (Normal User only)
class _PatientCountCard extends StatelessWidget {
  const _PatientCountCard();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    return StreamBuilder<int>(
      stream: PatientService.streamPendingPatientCount(),
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        return Container(
          padding: EdgeInsets.all(width * 0.04),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF9800), Color(0xFFF57C00)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(width * 0.03),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF9800).withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: width * 0.12,
                height: width * 0.12,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(width * 0.025),
                ),
                child: Center(
                  child: Icon(
                    Icons.medical_services_rounded,
                    color: Colors.white,
                    size: width * 0.06,
                  ),
                ),
              ),
              SizedBox(width: width * 0.035),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Patients',
                      style: TextStyle(
                        fontSize: width * 0.038,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: height * 0.003),
                    Text(
                      'Patients needing blood',
                      style: TextStyle(
                        fontSize: width * 0.028,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.035,
                  vertical: height * 0.008,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(width * 0.04),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: width * 0.045,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFF9800),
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

// Summary Card (Normal User)
class _SummaryCard extends StatelessWidget {
  final String bloodGroup;
  final int count;
  final bool isTotal;
  final double width;
  final double height;

  const _SummaryCard({
    required this.bloodGroup,
    required this.count,
    required this.isTotal,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(width * 0.04),
      decoration: BoxDecoration(
        color: isTotal ? AppColors.lightRed : AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(width * 0.03),
        border: Border.all(
          color: isTotal ? AppColors.primaryRed : AppColors.borderGrey,
          width: isTotal ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: width * 0.12,
            height: width * 0.12,
            decoration: BoxDecoration(
              color: isTotal
                  ? AppColors.primaryRed
                  : AppColors.primaryRed.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(width * 0.025),
            ),
            child: Center(
              child: Text(
                isTotal ? '\u{1FA78}' : bloodGroup,
                style: TextStyle(
                  fontSize: isTotal ? width * 0.055 : width * 0.035,
                  fontWeight: FontWeight.bold,
                  color: isTotal ? Colors.white : AppColors.primaryRed,
                ),
              ),
            ),
          ),
          SizedBox(width: width * 0.035),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTotal ? 'Total Active Donors' : 'Blood Group $bloodGroup',
                  style: TextStyle(
                    fontSize: width * 0.038,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: height * 0.003),
                Text(
                  isTotal
                      ? 'All blood groups combined'
                      : 'With active blood requests',
                  style: TextStyle(
                    fontSize: width * 0.028,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.035,
              vertical: height * 0.008,
            ),
            decoration: BoxDecoration(
              color: isTotal
                  ? AppColors.primaryRed
                  : AppColors.primaryRed.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(width * 0.04),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: width * 0.045,
                fontWeight: FontWeight.bold,
                color: isTotal ? Colors.white : AppColors.primaryRed,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════
// 🔓 ADMIN DONOR CARD (Pending/Donated aware)
// ══════════════════════════════════════════════
class _AdminDonorCard extends StatelessWidget {
  final Map<String, String> donor;
  final double width;
  final double height;
  final bool isPending;
  final VoidCallback onTap;
  final VoidCallback onMarkDonatedTap;

  const _AdminDonorCard({
    required this.donor,
    required this.width,
    required this.height,
    required this.isPending,
    required this.onTap,
    required this.onMarkDonatedTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = donor['name'] ?? 'Donor';
    final imageStr = donor['image'] ?? '';
    final requestBg = donor['requestBloodGroup'] ?? '';
    final requestLocation = donor['requestLocation'] ?? '';
    final requestUnits = donor['requestUnits'] ?? '';
    final requestContactPhone = donor['requestContactPhone'] ?? '';
    final requestWhatsappPhone = donor['requestWhatsappPhone'] ?? '';

    final imageProvider = ProfileImageHelper.resolve(savedImage: imageStr);

    return Container(
      padding: EdgeInsets.all(width * 0.035),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(width * 0.03),
        border: Border.all(
          color: isPending
              ? AppColors.borderGrey
              : AppColors.successGreen.withValues(alpha: 0.5),
          width: isPending ? 1 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: width * 0.06,
                backgroundColor: isPending
                    ? AppColors.lightRed
                    : AppColors.successGreen.withValues(alpha: 0.1),
                backgroundImage: imageProvider,
                child: imageProvider == null
                    ? Icon(
                        isPending
                            ? Icons.person_rounded
                            : Icons.check_circle_rounded,
                        color: isPending
                            ? AppColors.primaryRed
                            : AppColors.successGreen,
                        size: width * 0.07,
                      )
                    : null,
              ),
              SizedBox(width: width * 0.03),
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: width * 0.04,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (requestBg.isNotEmpty)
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
                    requestBg,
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
              color: isPending
                  ? const Color(0xFFF5F5F5)
                  : AppColors.successGreen.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(width * 0.02),
              border: Border.all(
                color: isPending
                    ? AppColors.borderGrey
                    : AppColors.successGreen.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isPending
                          ? Icons.bloodtype_rounded
                          : Icons.verified_rounded,
                      size: width * 0.038,
                      color: isPending
                          ? AppColors.primaryRed
                          : AppColors.successGreen,
                    ),
                    SizedBox(width: width * 0.015),
                    Text(
                      isPending ? 'Active Blood Request' : 'Request Donated',
                      style: TextStyle(
                        fontSize: width * 0.03,
                        fontWeight: FontWeight.bold,
                        color: isPending
                            ? AppColors.primaryRed
                            : AppColors.successGreen,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.02,
                        vertical: height * 0.002,
                      ),
                      decoration: BoxDecoration(
                        color: isPending
                            ? AppColors.warningOrange
                            : AppColors.successGreen,
                        borderRadius: BorderRadius.circular(width * 0.01),
                      ),
                      child: Text(
                        isPending ? 'PENDING' : 'DONATED',
                        style: TextStyle(
                          fontSize: width * 0.022,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: height * 0.01),
                if (requestLocation.isNotEmpty)
                  _detailRow(
                    Icons.location_on_rounded,
                    'Location',
                    requestLocation,
                    width,
                    height,
                  ),
                if (requestUnits.isNotEmpty)
                  _detailRow(
                    Icons.water_drop_rounded,
                    'Units Donate',
                    requestUnits,
                    width,
                    height,
                  ),
                if (requestContactPhone.isNotEmpty)
                  _detailRow(
                    Icons.phone_rounded,
                    'Contact',
                    requestContactPhone,
                    width,
                    height,
                  ),
                if (requestWhatsappPhone.isNotEmpty)
                  _detailRow(
                    Icons.chat_rounded,
                    'WhatsApp',
                    requestWhatsappPhone,
                    width,
                    height,
                    iconColor: const Color(0xFF25D366),
                  ),
              ],
            ),
          ),

          // ✅ Action Buttons: Only for Pending
          if (isPending) ...[
            SizedBox(height: height * 0.012),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (requestContactPhone.isNotEmpty)
                  GestureDetector(
                    onTap: () =>
                        UrlHelper.makePhoneCall(context, requestContactPhone),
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
                if (requestContactPhone.isNotEmpty)
                  SizedBox(width: width * 0.02),
                if (requestWhatsappPhone.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      final whatsappUrl =
                          'https://wa.me/${requestWhatsappPhone.replaceAll(RegExp(r'[^0-9]'), '')}';
                      UrlHelper.openUrl(context, whatsappUrl);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.03,
                        vertical: height * 0.007,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF25D366).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(width * 0.02),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.chat_rounded,
                            size: width * 0.035,
                            color: const Color(0xFF25D366),
                          ),
                          SizedBox(width: width * 0.01),
                          Text(
                            'WhatsApp',
                            style: TextStyle(
                              fontSize: width * 0.028,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF25D366),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                SizedBox(width: width * 0.02),

                // Mark as Donated Button
                GestureDetector(
                  onTap: onMarkDonatedTap,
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
                          'Mark Donated',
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
        ],
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String value,
    double width,
    double height, {
    Color? iconColor,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: height * 0.008),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: width * 0.038,
            color: iconColor ?? AppColors.textSecondary,
          ),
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
