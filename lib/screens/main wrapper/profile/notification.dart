import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/profile/notification_and%20_settingprovider.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:blood_connect/widgets/custom_primary_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NotificationSettingsProvider(),
      child: const _NotificationSettingsView(),
    );
  }
}

class _NotificationSettingsView extends StatelessWidget {
  const _NotificationSettingsView();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.watch<NotificationSettingsProvider>();

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Responsive.maxContentWidth),
          child: SafeArea(
            child: Column(
          children: [
            // ── Header ──
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.04,
                vertical: height * 0.01,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CustomBackButton(),
                  Text(
                    'Notification Settings',
                    style: TextStyle(
                      fontSize: width * 0.048,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(width: width * 0.1),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: height * 0.015),

                    // ── Master Push ──
                    _SectionCard(
                      children: [
                        _ToggleTile(
                          icon: Icons.notifications_active_outlined,
                          title: 'Push Notifications',
                          subtitle: 'Enable or disable all app alerts',
                          value: provider.pushEnabled,
                          onChanged: context
                              .read<NotificationSettingsProvider>()
                              .togglePush,
                        ),
                      ],
                    ),

                    SizedBox(height: height * 0.025),

                    // ── Alert Types ──
                    Text(
                      'Alert Types',
                      style: TextStyle(
                        fontSize: width * 0.038,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: height * 0.012),

                    _SectionCard(
                      children: [
                        _ToggleTile(
                          icon: Icons.location_on_outlined,
                          title: 'Nearby Blood Requests',
                          subtitle: 'Urgent requests near your location',
                          value: provider.nearbyRequests,
                          enabled: provider.pushEnabled,
                          onChanged: context
                              .read<NotificationSettingsProvider>()
                              .toggleNearbyRequests,
                        ),
                        _divider(width),
                        _ToggleTile(
                          icon: Icons.mark_email_read_outlined,
                          title: 'Request Updates',
                          subtitle: 'Accepted, rejected or fulfilled',
                          value: provider.requestUpdates,
                          enabled: provider.pushEnabled,
                          onChanged: context
                              .read<NotificationSettingsProvider>()
                              .toggleRequestUpdates,
                        ),
                        _divider(width),
                        _ToggleTile(
                          icon: Icons.water_drop_outlined,
                          title: 'Donation Reminders',
                          subtitle: 'Remind when you can donate again',
                          value: provider.donationReminders,
                          enabled: provider.pushEnabled,
                          onChanged: context
                              .read<NotificationSettingsProvider>()
                              .toggleDonationReminders,
                        ),
                        _divider(width),
                        _ToggleTile(
                          icon: Icons.campaign_outlined,
                          title: 'Awareness Campaigns',
                          subtitle: 'Blood drives and health tips',
                          value: provider.campaigns,
                          enabled: provider.pushEnabled,
                          onChanged: context
                              .read<NotificationSettingsProvider>()
                              .toggleCampaigns,
                        ),
                        _divider(width),
                        _ToggleTile(
                          icon: Icons.person_add_alt_1_outlined,
                          title: 'New Donors',
                          subtitle: 'When new donors join nearby',
                          value: provider.newDonors,
                          enabled: provider.pushEnabled,
                          onChanged: context
                              .read<NotificationSettingsProvider>()
                              .toggleNewDonors,
                        ),
                      ],
                    ),

                    SizedBox(height: height * 0.025),

                    // ── Channels ──
                    Text(
                      'Other Channels',
                      style: TextStyle(
                        fontSize: width * 0.038,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: height * 0.012),

                    _SectionCard(
                      children: [
                        _ToggleTile(
                          icon: Icons.email_outlined,
                          title: 'Email Notifications',
                          subtitle: 'Receive updates on your email',
                          value: provider.emailEnabled,
                          onChanged: context
                              .read<NotificationSettingsProvider>()
                              .toggleEmail,
                        ),
                        _divider(width),
                        _ToggleTile(
                          icon: Icons.sms_outlined,
                          title: 'SMS Notifications',
                          subtitle: 'Receive alerts via SMS',
                          value: provider.smsEnabled,
                          onChanged: context
                              .read<NotificationSettingsProvider>()
                              .toggleSms,
                        ),
                      ],
                    ),

                    SizedBox(height: height * 0.02),

                    // Info note
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(width * 0.035),
                      decoration: BoxDecoration(
                        color: AppColors.lightRed.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(width * 0.03),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppColors.primaryRed,
                            size: width * 0.05,
                          ),
                          SizedBox(width: width * 0.025),
                          Expanded(
                            child: Text(
                              'Turning off nearby request alerts may delay life-saving connections. We recommend keeping urgent alerts ON.',
                              style: TextStyle(
                                fontSize: width * 0.032,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: height * 0.03),

                    CustomPrimaryButton(
                      text: provider.isLoading ? 'Saving...' : 'Save Settings',
                      isLoading: provider.isLoading,
                      onTap: provider.isLoading
                          ? null
                          : () => context
                                .read<NotificationSettingsProvider>()
                                .saveSettings(context),
                    ),

                    SizedBox(height: height * 0.03),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);
  }

  Widget _divider(double width) {
    return Padding(
      padding: EdgeInsets.only(left: width * 0.12),
      child: const Divider(
        height: 1,
        thickness: 1,
        color: AppColors.borderGrey,
      ),
    );
  }
}

// ── Card wrapper ──
class _SectionCard extends StatelessWidget {
  final List<Widget> children;

  const _SectionCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final width = Responsive.mobileSize(context).width;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(width * 0.035),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Column(children: children),
    );
  }
}

// ── Toggle row ──
class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final width = size.width;
    final height = size.height;

    final titleColor = enabled
        ? AppColors.textPrimary
        : AppColors.textSecondary;
    final iconColor = enabled ? AppColors.primaryRed : AppColors.textHint;

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.035,
          vertical: height * 0.014,
        ),
        child: Row(
          children: [
            Container(
              width: width * 0.1,
              height: width * 0.1,
              decoration: BoxDecoration(
                color: AppColors.lightRed.withValues(
                  alpha: enabled ? 0.7 : 0.35,
                ),
                borderRadius: BorderRadius.circular(width * 0.025),
              ),
              child: Icon(icon, color: iconColor, size: width * 0.05),
            ),
            SizedBox(width: width * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: width * 0.036,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  SizedBox(height: height * 0.003),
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
            Switch.adaptive(
              value: value,
              onChanged: enabled ? onChanged : null,
              activeThumbColor: AppColors.primaryRed,
              activeTrackColor: AppColors.primaryRed.withValues(alpha: 0.35),
            ),
          ],
        ),
      ),
    );
  }
}
