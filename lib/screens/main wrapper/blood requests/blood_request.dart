import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/request/request_provider.dart';
import 'package:blood_connect/screens/main%20wrapper/blood%20requests/create_request.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BloodRequestsScreen extends StatelessWidget {
  const BloodRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Global RequestsProvider (main.dart mein register)
    return const _BloodRequestsView();
  }
}

class _BloodRequestsView extends StatelessWidget {
  const _BloodRequestsView();

  // ─────────────────────────────────────────────
  // 🟢 CONFIRM CANCEL DIALOG
  // ─────────────────────────────────────────────
  void _confirmCancel(BuildContext context, String requestId) {
    final width = Responsive.mobileSize(context).width;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(width * 0.04),
          ),
          title: Text(
            'Cancel Request?',
            style: TextStyle(
              fontSize: width * 0.045,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'This request will be removed from open lists. You can create a new one anytime.',
            style: TextStyle(fontSize: width * 0.033),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Keep',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await context.read<RequestsProvider>().cancelRequest(
                  context,
                  requestId,
                );
              },
              child: const Text(
                'Cancel Request',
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

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.watch<RequestsProvider>();
    final requests = provider.filteredRequests;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,

      // 🟢 Create Request FAB
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryRed,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateRequestScreen()),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
          child: Column(
            children: [
              SizedBox(height: height * 0.018),

              // ─── Header ───
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'My Requests',
                    style: TextStyle(
                      fontSize: width * 0.055,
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

              SizedBox(height: height * 0.008),

              // Subtitle
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'All blood requests created by you',
                  style: TextStyle(
                    fontSize: width * 0.033,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),

              SizedBox(height: height * 0.02),

              // ─── Filter Tabs ───
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _FilterTab(
                    title: 'All',
                    isActive: provider.selectedTab == RequestTab.all,
                    onTap: () => provider.changeTab(RequestTab.all),
                  ),
                  _FilterTab(
                    title: 'Urgent',
                    isActive: provider.selectedTab == RequestTab.urgent,
                    onTap: () => provider.changeTab(RequestTab.urgent),
                  ),
                  _FilterTab(
                    title: 'Near Me',
                    isActive: provider.selectedTab == RequestTab.nearMe,
                    onTap: () => provider.changeTab(RequestTab.nearMe),
                  ),
                ],
              ),

              const Divider(
                color: AppColors.borderGrey,
                thickness: 1,
                height: 1,
              ),

              SizedBox(height: height * 0.02),

              // ─── Live List ───
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryRed,
                        ),
                      )
                    : provider.error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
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
                                onPressed: () =>
                                    context.read<RequestsProvider>().retry(),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : requests.isEmpty
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(width * 0.06),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: width * 0.15,
                                color: AppColors.textHint,
                              ),
                              SizedBox(height: height * 0.015),
                              Text(
                                'No requests yet',
                                style: TextStyle(
                                  fontSize: width * 0.04,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: height * 0.008),
                              Text(
                                'Tap + to create your first blood request.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: width * 0.033,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: requests.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(height: height * 0.015),
                        itemBuilder: (context, index) {
                          final req = requests[index];
                          final id = req['id']?.toString() ?? '';

                          return _RequestCard(
                            bloodGroup: req['bloodGroup']?.toString() ?? 'O+',
                            hospital:
                                req['hospitalName']?.toString() ?? 'Hospital',
                            distance: provider.formatDistanceOrTime(req),
                            isUrgent: req['isUrgent'] == true,
                            onTap: () {},
                            onCancel: id.isEmpty
                                ? null
                                : () => _confirmCancel(context, id),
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
// FILTER TAB
// ─────────────────────────────────────────────
class _FilterTab extends StatelessWidget {
  final String title;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterTab({
    required this.title,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: width * 0.035,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isActive ? AppColors.primaryRed : AppColors.textSecondary,
            ),
          ),
          SizedBox(height: height * 0.01),
          Container(
            height: height * 0.004,
            width: width * 0.1,
            decoration: BoxDecoration(
              color: isActive ? AppColors.primaryRed : Colors.transparent,
              borderRadius: BorderRadius.circular(width * 0.005),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// REQUEST CARD (with optional Cancel button)
// ─────────────────────────────────────────────
class _RequestCard extends StatelessWidget {
  final String bloodGroup;
  final String hospital;
  final String distance;
  final bool isUrgent;
  final VoidCallback onTap;
  final VoidCallback? onCancel;

  const _RequestCard({
    required this.bloodGroup,
    required this.hospital,
    required this.distance,
    required this.isUrgent,
    required this.onTap,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(width * 0.035),
        decoration: BoxDecoration(
          color: AppColors.backgroundWhite,
          borderRadius: BorderRadius.circular(width * 0.03),
          border: Border.all(color: AppColors.borderGrey),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Blood Icon
            Container(
              width: width * 0.12,
              height: width * 0.12,
              decoration: const BoxDecoration(
                color: AppColors.lightRed,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.water_drop,
                color: AppColors.primaryRed,
                size: width * 0.06,
              ),
            ),
            SizedBox(width: width * 0.035),

            // Middle text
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
                  SizedBox(height: height * 0.004),
                  Text(
                    hospital,
                    style: TextStyle(
                      fontSize: width * 0.033,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: height * 0.003),
                  Text(
                    distance,
                    style: TextStyle(
                      fontSize: width * 0.03,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Right side: badge + cancel
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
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

                if (onCancel != null) ...[
                  SizedBox(height: height * 0.01),
                  InkWell(
                    onTap: onCancel,
                    borderRadius: BorderRadius.circular(width * 0.02),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.03,
                        vertical: height * 0.008,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightRed,
                        borderRadius: BorderRadius.circular(width * 0.02),
                        border: Border.all(
                          color: AppColors.primaryRed.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.close_rounded,
                            size: width * 0.035,
                            color: AppColors.primaryRed,
                          ),
                          SizedBox(width: width * 0.01),
                          Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: width * 0.03,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryRed,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
