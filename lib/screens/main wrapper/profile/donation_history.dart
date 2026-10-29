import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/history/donation_history_provider.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DonationHistoryScreen extends StatelessWidget {
  // null = current logged-in user
  final String? userId;
  final String? userName;

  const DonationHistoryScreen({super.key, this.userId, this.userName});

  @override
  Widget build(BuildContext context) {
    final effectiveUserId = (userId != null && userId!.trim().isNotEmpty)
        ? userId!.trim()
        : (FirebaseAuth.instance.currentUser?.uid ?? '');

    return ChangeNotifierProvider(
      create: (_) => DonationHistoryProvider(targetUserId: effectiveUserId),
      child: _DonationHistoryView(
        userName: userName,
        targetUserId: effectiveUserId,
      ),
    );
  }
}

class _DonationHistoryView extends StatelessWidget {
  final String? userName;
  final String targetUserId;

  const _DonationHistoryView({this.userName, required this.targetUserId});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.watch<DonationHistoryProvider>();
    final list = provider.donations;

    final title = (userName != null && userName!.trim().isNotEmpty)
        ? "$userName's History"
        : 'Donation History';

    return Scaffold(
      backgroundColor: AppColors.backgroundOffWhite,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
          child: Column(
            children: [
              SizedBox(height: height * 0.01),
              Row(
                children: [
                  const CustomBackButton(),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: width * 0.048,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.1),
                ],
              ),
              SizedBox(height: height * 0.01),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Auto-tracked from blood requests',
                  style: TextStyle(
                    fontSize: width * 0.033,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              SizedBox(height: height * 0.02),
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryRed,
                        ),
                      )
                    : provider.error != null && list.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              provider.error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red),
                            ),
                            TextButton(
                              onPressed: () => context
                                  .read<DonationHistoryProvider>()
                                  .retry(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : list.isEmpty
                    ? Center(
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
                                Icons.history_rounded,
                                size: width * 0.1,
                                color: AppColors.primaryRed.withValues(alpha: 0.4),
                              ),
                            ),
                            SizedBox(height: height * 0.02),
                            Text(
                              'No donation history yet',
                              style: TextStyle(
                                fontSize: width * 0.04,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: height * 0.006),
                            Text(
                              'History appears when this user\ncreates blood requests.',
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
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: list.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(height: height * 0.012),
                        itemBuilder: (context, index) {
                          final item = list[index];
                          return _HistoryCard(
                            date: item['donationDate']?.toString() ?? '—',
                            hospital:
                                item['hospitalName']?.toString() ?? 'Hospital',
                            units: item['units']?.toString() ?? '1 Unit',
                            bloodGroup: item['bloodGroup']?.toString() ?? '',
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

class _HistoryCard extends StatelessWidget {
  final String date;
  final String hospital;
  final String units;
  final String bloodGroup;

  const _HistoryCard({
    required this.date,
    required this.hospital,
    required this.units,
    required this.bloodGroup,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    return Container(
      padding: EdgeInsets.all(width * 0.035),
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
      child: Row(
        children: [
          Container(
            width: width * 0.11,
            height: width * 0.11,
            decoration: const BoxDecoration(
              color: AppColors.lightRed,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.water_drop_rounded,
              color: AppColors.primaryRed,
              size: width * 0.05,
            ),
          ),
          SizedBox(width: width * 0.035),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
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
                if (bloodGroup.isNotEmpty) ...[
                  SizedBox(height: height * 0.003),
                  Text(
                    bloodGroup,
                    style: TextStyle(
                      fontSize: width * 0.03,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryRed,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            units,
            style: TextStyle(
              fontSize: width * 0.033,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
