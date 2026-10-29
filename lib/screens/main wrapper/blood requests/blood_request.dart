import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/request/request_provider.dart';
import 'package:blood_connect/screens/main%20wrapper/blood%20requests/create_request.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/utils/url_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BloodRequestsScreen extends StatelessWidget {
  const BloodRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.watch<RequestsProvider>();
    final list = provider.currentTabRequests;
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

              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CustomBackButton(),
                  Text(
                    isAdmin ? 'All Requests' : 'My Requests',
                    style: TextStyle(
                      fontSize: width * 0.048,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  SizedBox(width: width * 0.1),
                ],
              ),

              SizedBox(height: height * 0.01),
              Padding(
                padding: EdgeInsets.only(left: width * 0.01),
                child: Text(
                  isAdmin
                      ? 'Manage all donor blood requests'
                      : 'Manage and track your active blood requests',
                  style: TextStyle(
                    fontSize: width * 0.032,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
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
                        Icons.opacity_rounded,
                        color: AppColors.primaryRed,
                        size: width * 0.05,
                      ),
                      SizedBox(width: width * 0.02),
                      Text(
                        'Total Blood Requests: ${provider.totalCount}',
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

              // ✅ Double-tab buttons (Pending & Donated)
              Row(
                children: [
                  Expanded(
                    child: _TabButton(
                      label: 'Pending',
                      count: provider.pendingCount,
                      isSelected: provider.selectedTab == RequestTab.pending,
                      color: AppColors.warningOrange,
                      onTap: () => provider.changeTab(RequestTab.pending),
                      width: width,
                      height: height,
                    ),
                  ),
                  SizedBox(width: width * 0.025),
                  Expanded(
                    child: _TabButton(
                      label: 'Donated',
                      count: provider.donatedCount,
                      isSelected: provider.selectedTab == RequestTab.donated,
                      color: AppColors.successGreen,
                      onTap: () => provider.changeTab(RequestTab.donated),
                      width: width,
                      height: height,
                    ),
                  ),
                ],
              ),

              SizedBox(height: height * 0.02),

              // ── Requests List ──
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryRed,
                        ),
                      )
                    : list.isEmpty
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
                                provider.selectedTab == RequestTab.pending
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
                              provider.selectedTab == RequestTab.pending
                                  ? 'No pending blood requests yet.'
                                  : 'No completed requests yet.',
                              style: TextStyle(
                                fontSize: width * 0.04,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: list.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(height: height * 0.012),
                        itemBuilder: (context, index) {
                          final req = list[index];
                          final isPending =
                              provider.selectedTab == RequestTab.pending;
                          return _MyRequestCard(
                            req: req,
                            width: width,
                            height: height,
                            isAdmin: isAdmin,
                            isPending: isPending,
                            onCancelTap: () =>
                                provider.cancelRequest(context, req['id']),
                            onMarkDonatedTap: () =>
                                provider.markAsDonated(context, req['id']),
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
          (!isAdmin && provider.selectedTab == RequestTab.pending)
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateRequestScreen(),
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

// ── Tab Button Widget ──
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

// ── Request Card ──
class _MyRequestCard extends StatelessWidget {
  final Map<String, dynamic> req;
  final double width;
  final double height;
  final bool isAdmin;
  final bool isPending;
  final VoidCallback onCancelTap;
  final VoidCallback onMarkDonatedTap;

  const _MyRequestCard({
    required this.req,
    required this.width,
    required this.height,
    required this.isAdmin,
    required this.isPending,
    required this.onCancelTap,
    required this.onMarkDonatedTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = req['bloodGroup'] ?? 'O+';
    final location = req['location'] ?? 'Not set';
    final units = req['units'] ?? '1 Unit';
    final requesterPhone = req['requesterPhone']?.toString() ?? '';
    final requesterName = req['requesterName'] ?? 'Donor';

    return Container(
      padding: EdgeInsets.all(width * 0.04),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(width * 0.03),
        border: Border.all(
          color: !isPending
              ? AppColors.successGreen.withValues(alpha: 0.5)
              : AppColors.borderGrey,
          width: !isPending ? 1.5 : 1,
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
        children: [
          Row(
            children: [
              // Blood Icon Circle
              Container(
                width: width * 0.12,
                height: width * 0.12,
                decoration: BoxDecoration(
                  color: isPending
                      ? AppColors.lightRed
                      : AppColors.successGreen.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPending ? Icons.bloodtype_rounded : Icons.check_circle,
                  color: isPending
                      ? AppColors.primaryRed
                      : AppColors.successGreen,
                  size: width * 0.065,
                ),
              ),
              SizedBox(width: width * 0.035),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$bg Blood Required',
                      style: TextStyle(
                        fontSize: width * 0.038,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: height * 0.003),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: width * 0.032,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(width: width * 0.01),
                        Expanded(
                          child: Text(
                            location,
                            style: TextStyle(
                              fontSize: width * 0.03,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: height * 0.003),
                    Text(
                      'Units Donate: $units',
                      style: TextStyle(
                        fontSize: width * 0.028,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isAdmin) ...[
                      SizedBox(height: height * 0.003),
                      Text(
                        'Added By: $requesterName',
                        style: TextStyle(
                          fontSize: width * 0.028,
                          color: AppColors.primaryRed,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Right Actions: Badges or Cancel Button
              if (!isAdmin && isPending)
                TextButton(
                  onPressed: onCancelTap,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryRed,
                    padding: EdgeInsets.symmetric(horizontal: width * 0.02),
                  ),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: width * 0.032,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              if (!isPending)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.025,
                    vertical: height * 0.005,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successGreen,
                    borderRadius: BorderRadius.circular(width * 0.015),
                  ),
                  child: Text(
                    'DONATED',
                    style: TextStyle(
                      fontSize: width * 0.026,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),

          // ✅ Admin Buttons (Call & Mark Donated)
          if (isAdmin && isPending) ...[
            SizedBox(height: height * 0.012),
            const Divider(height: 1, color: AppColors.borderGrey),
            SizedBox(height: height * 0.01),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Call
                if (requesterPhone.isNotEmpty)
                  GestureDetector(
                    onTap: () =>
                        UrlHelper.makePhoneCall(context, requesterPhone),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.03,
                        vertical: height * 0.006,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightRed,
                        borderRadius: BorderRadius.circular(width * 0.015),
                      ),
                      child: Row(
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
                SizedBox(width: width * 0.02),
                // Mark Donated
                GestureDetector(
                  onTap: onMarkDonatedTap,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.03,
                      vertical: height * 0.006,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(width * 0.015),
                      border: Border.all(
                        color: AppColors.successGreen.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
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
}
