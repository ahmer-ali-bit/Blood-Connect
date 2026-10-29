import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/patient/patient_provider.dart';
import 'package:blood_connect/screens/main%20wrapper/patient/create_patient_request.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/utils/url_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PatientScreen extends StatelessWidget {
  const PatientScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.watch<PatientProvider>();
    final isAdmin = provider.canSeeAllRequests;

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
                isAdmin ? 'All Patients' : 'My Patients',
                style: TextStyle(
                  fontSize: width * 0.055,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryNavy,
                ),
              ),
              SizedBox(height: height * 0.005),
              Text(
                isAdmin
                    ? 'Manage all patient blood requests'
                    : 'Track patients needing blood',
                style: TextStyle(
                  fontSize: width * 0.032,
                  color: AppColors.textSecondary,
                ),
              ),

              SizedBox(height: height * 0.02),

              // ✅ Admin Total Count Badge
              if (isAdmin)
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
                        Icons.medical_services_rounded,
                        color: AppColors.primaryRed,
                        size: width * 0.05,
                      ),
                      SizedBox(width: width * 0.02),
                      Text(
                        'Total Patient Requests: ${provider.totalCount}',
                        style: TextStyle(
                          fontSize: width * 0.035,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryRed,
                        ),
                      ),
                    ],
                  ),
                ),

              if (isAdmin) SizedBox(height: height * 0.015),

              // ✅ TABS: Pending & Cleared (with counts)
              Row(
                children: [
                  Expanded(
                    child: _TabButton(
                      label: 'Pending',
                      count: provider.pendingCount,
                      isSelected: provider.selectedTab == PatientTab.pending,
                      color: AppColors.warningOrange,
                      onTap: () => provider.changeTab(PatientTab.pending),
                      width: width,
                      height: height,
                    ),
                  ),
                  SizedBox(width: width * 0.025),
                  Expanded(
                    child: _TabButton(
                      label: 'Cleared',
                      count: provider.clearedCount,
                      isSelected: provider.selectedTab == PatientTab.cleared,
                      color: AppColors.successGreen,
                      onTap: () => provider.changeTab(PatientTab.cleared),
                      width: width,
                      height: height,
                    ),
                  ),
                ],
              ),

              SizedBox(height: height * 0.015),

              // Requests List
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryRed,
                        ),
                      )
                    : provider.currentTabRequests.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: EdgeInsets.all(width * 0.04),
                              decoration: BoxDecoration(
                                color: AppColors.lightRed.withValues(
                                  alpha: 0.3,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                provider.selectedTab == PatientTab.pending
                                    ? Icons.hourglass_empty_rounded
                                    : Icons.check_circle_outline_rounded,
                                size: width * 0.1,
                                color: AppColors.primaryRed.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                            ),
                            SizedBox(height: height * 0.02),
                            Text(
                              provider.selectedTab == PatientTab.pending
                                  ? (isAdmin
                                        ? 'No pending patient requests.'
                                        : 'No pending requests yet.')
                                  : (isAdmin
                                        ? 'No cleared requests yet.'
                                        : 'No cleared requests yet.'),
                              style: TextStyle(
                                fontSize: width * 0.04,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (!isAdmin &&
                                provider.selectedTab == PatientTab.pending) ...[
                              SizedBox(height: height * 0.006),
                              Text(
                                'Tap "+" button below to add a patient.',
                                style: TextStyle(
                                  fontSize: width * 0.03,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: provider.currentTabRequests.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(height: height * 0.012),
                        itemBuilder: (context, index) {
                          final req = provider.currentTabRequests[index];
                          final isPending =
                              provider.selectedTab == PatientTab.pending;
                          return _PatientCard(
                            req: req,
                            width: width,
                            height: height,
                            isAdmin: isAdmin,
                            isPending: isPending,
                            onCancelTap: () => provider.cancelPatientRequest(
                              context,
                              req['id'],
                            ),
                            onClearTap: () =>
                                provider.markAsCleared(context, req['id']),
                            onCallTap: () {
                              final phone =
                                  req['contactPhone']?.toString() ?? '';
                              if (phone.isNotEmpty) {
                                UrlHelper.makePhoneCall(context, phone);
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),

      // FAB only for normal users on pending tab
      floatingActionButton:
          (!isAdmin && provider.selectedTab == PatientTab.pending)
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreatePatientRequestScreen(),
                  ),
                );
              },
              backgroundColor: AppColors.primaryRed,
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(width * 0.04),
              ),
              child: Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: width * 0.08,
              ),
            )
          : null,
    );
  }
}

// ══════════════════════════════════════════════
// 🔘 TAB BUTTON WIDGET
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

// ══════════════════════════════════════════════
// 🏥 PATIENT CARD WIDGET
// ══════════════════════════════════════════════
class _PatientCard extends StatelessWidget {
  final Map<String, dynamic> req;
  final double width;
  final double height;
  final bool isAdmin;
  final bool isPending;
  final VoidCallback onCancelTap;
  final VoidCallback onClearTap;
  final VoidCallback onCallTap;

  const _PatientCard({
    required this.req,
    required this.width,
    required this.height,
    required this.isAdmin,
    required this.isPending,
    required this.onCancelTap,
    required this.onClearTap,
    required this.onCallTap,
  });

  @override
  Widget build(BuildContext context) {
    final patientName = req['patientName'] ?? 'Unknown';
    final bg = req['bloodGroup'] ?? 'O+';
    final hospital = req['hospitalName'] ?? 'N/A';
    final disease = req['disease'] ?? 'N/A';
    final gender = req['gender'] ?? 'N/A';
    final location = req['location'] ?? 'N/A';
    final units = req['units'] ?? '1 Unit';
    final contactPhone = req['contactPhone']?.toString() ?? '';
    final isUrgent = req['isUrgent'] == true;
    final requesterName = req['requesterName'] ?? 'User';

    return Container(
      padding: EdgeInsets.all(width * 0.035),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(width * 0.03),
        border: Border.all(
          color: isPending && isUrgent
              ? AppColors.primaryRed.withValues(alpha: 0.5)
              : AppColors.borderGrey,
          width: isPending && isUrgent ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isPending && isUrgent
                ? AppColors.primaryRed.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                width: width * 0.11,
                height: width * 0.11,
                decoration: BoxDecoration(
                  color: isPending
                      ? AppColors.lightRed
                      : AppColors.successGreen.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPending ? Icons.person_rounded : Icons.check_circle_rounded,
                  color: isPending
                      ? AppColors.primaryRed
                      : AppColors.successGreen,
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
              // Blood Group Badge
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.025,
                  vertical: height * 0.005,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryRed,
                  borderRadius: BorderRadius.circular(width * 0.015),
                ),
                child: Text(
                  bg,
                  style: TextStyle(
                    fontSize: width * 0.03,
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
              color: isPending
                  ? (isUrgent
                        ? AppColors.primaryRed.withValues(alpha: 0.08)
                        : const Color(0xFFF5F5F5))
                  : AppColors.successGreen.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(width * 0.02),
              border: Border.all(
                color: isPending
                    ? (isUrgent
                          ? AppColors.primaryRed.withValues(alpha: 0.3)
                          : AppColors.borderGrey)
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
                          ? Icons.medical_services_rounded
                          : Icons.verified_rounded,
                      size: width * 0.038,
                      color: isPending
                          ? AppColors.primaryRed
                          : AppColors.successGreen,
                    ),
                    SizedBox(width: width * 0.015),
                    Text(
                      isPending ? 'Patient Details' : 'Request Cleared',
                      style: TextStyle(
                        fontSize: width * 0.03,
                        fontWeight: FontWeight.bold,
                        color: isPending
                            ? AppColors.primaryRed
                            : AppColors.successGreen,
                      ),
                    ),
                    const Spacer(),
                    // Status Badge
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.02,
                        vertical: height * 0.002,
                      ),
                      decoration: BoxDecoration(
                        color: isPending
                            ? (isUrgent
                                  ? AppColors.primaryRed
                                  : AppColors.warningOrange)
                            : AppColors.successGreen,
                        borderRadius: BorderRadius.circular(width * 0.01),
                      ),
                      child: Text(
                        isPending
                            ? (isUrgent ? 'URGENT' : 'PENDING')
                            : 'CLEARED',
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
                if (isAdmin)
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

          // Action Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Call Button (Admin only, pending tab)
              if (isAdmin && isPending && contactPhone.isNotEmpty)
                GestureDetector(
                  onTap: onCallTap,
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
              if (isAdmin && isPending && contactPhone.isNotEmpty)
                SizedBox(width: width * 0.02),

              // ✅ Mark as Cleared Button (Admin only, pending tab)
              if (isAdmin && isPending)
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

              // Cancel Button (Normal user only, pending tab)
              if (!isAdmin && isPending)
                TextButton(
                  onPressed: onCancelTap,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryRed,
                    padding: EdgeInsets.symmetric(horizontal: width * 0.03),
                  ),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: width * 0.032,
                      fontWeight: FontWeight.bold,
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
