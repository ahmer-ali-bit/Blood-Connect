import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/community/community_provider.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/utils/url_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CommunityProvider(),
      child: const _CommunityView(),
    );
  }
}

class _CommunityView extends StatelessWidget {
  const _CommunityView();

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;
    final provider = context.read<CommunityProvider>();

    return Scaffold(
      backgroundColor: AppColors.backgroundOffWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: height * 0.02),

              // ── Header (Deep Navy) ──
              Text(
                'Community',
                style: TextStyle(
                  fontSize: width * 0.065,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryNavy,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: height * 0.005),
              Text(
                'Connect with Patient Welfare Society (PWS)®',
                style: TextStyle(
                  fontSize: width * 0.035,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),

              SizedBox(height: height * 0.03),

              // ── PWS Professional Intro Card (Navy Theme) ──
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(width * 0.05),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryNavy, Color(0xFF15335E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(width * 0.045),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryNavy.withValues(alpha: 0.25),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(width * 0.03),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        'assets/images/top_splash.png', // Using PWS Logo
                        width: width * 0.12,
                        height: width * 0.12,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.volunteer_activism_rounded,
                          color: AppColors.primaryRed,
                          size: width * 0.1,
                        ),
                      ),
                    ),
                    SizedBox(height: height * 0.015),
                    Text(
                      'PWS BloodConnect',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: width * 0.05,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: height * 0.01),
                    Text(
                      'Join our official platforms to stay updated with the latest campaigns, blood drives, and welfare activities.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: width * 0.032,
                        height: 1.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: height * 0.035),

              // ── Contact Card (Clean White NGO Look) ──
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  vertical: height * 0.01,
                  horizontal: width * 0.02,
                ),
                decoration: BoxDecoration(
                  color: AppColors.backgroundWhite,
                  borderRadius: BorderRadius.circular(width * 0.04),
                  border: Border.all(
                    color: AppColors.borderGrey.withValues(alpha: 0.6),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryNavy.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Email ListTile
                    ListTile(
                      onTap: () => UrlHelper.sendEmail(
                        context,
                        'patientwelfersocity012@gmail.com',
                      ),
                      leading: Container(
                        padding: EdgeInsets.all(width * 0.025),
                        decoration: BoxDecoration(
                          color: AppColors.primaryNavy.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.email_rounded,
                          color: AppColors.primaryNavy,
                          size: width * 0.06,
                        ),
                      ),
                      title: Text(
                        'Email Address',
                        style: TextStyle(
                          fontSize: width * 0.035,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        'patientwelfaresociety012@gmail.com',
                        style: TextStyle(
                          fontSize: width * 0.03,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: width * 0.035,
                        color: AppColors.borderGrey,
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.only(left: width * 0.18),
                      child: const Divider(
                        height: 1,
                        color: AppColors.borderGrey,
                      ),
                    ),

                    // Phone Helpline ListTile
                    ListTile(
                      onTap: () =>
                          UrlHelper.makePhoneCall(context, '+92 300 1234567'),
                      leading: Container(
                        padding: EdgeInsets.all(width * 0.025),
                        decoration: BoxDecoration(
                          color: AppColors.primaryRed.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.phone_in_talk_rounded,
                          color: AppColors.primaryRed,
                          size: width * 0.06,
                        ),
                      ),
                      title: Text(
                        'Helpline',
                        style: TextStyle(
                          fontSize: width * 0.035,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '+923000174308',
                        style: TextStyle(
                          fontSize: width * 0.03,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: width * 0.035,
                        color: AppColors.borderGrey,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: height * 0.04),

              // ── Section Title: Social Platforms ──
              Text(
                'Our Social Platforms',
                style: TextStyle(
                  fontSize: width * 0.045,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNavy,
                ),
              ),
              SizedBox(height: height * 0.02),

              // ── Social Media Grid (Using Assets) ──
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: width * 0.035,
                crossAxisSpacing: width * 0.035,
                childAspectRatio: 1.05,
                children: [
                  _SocialCard(
                    title: 'WhatsApp',
                    subtitle: 'Join Channel',
                    assetPath: 'assets/images/whatsapp.png',
                    brandColor: const Color(0xFF25D366),
                    onTap: () =>
                        provider.openSocialLink(context, provider.whatsapp),
                  ),
                  _SocialCard(
                    title: 'Facebook',
                    subtitle: 'Official Page',
                    assetPath: 'assets/images/facebook.png',
                    brandColor: const Color(0xFF1877F2),
                    onTap: () =>
                        provider.openSocialLink(context, provider.fbPage),
                  ),
                  _SocialCard(
                    title: 'FB Group',
                    subtitle: 'Community',
                    assetPath: 'assets/images/fb_group.png',
                    brandColor: const Color(0xFF1877F2),
                    onTap: () =>
                        provider.openSocialLink(context, provider.fbGroup),
                  ),
                  _SocialCard(
                    title: 'YouTube',
                    subtitle: 'Watch Videos',
                    assetPath: 'assets/images/youtube.png',
                    brandColor: const Color(0xFFFF0000),
                    onTap: () =>
                        provider.openSocialLink(context, provider.youtube),
                  ),
                  _SocialCard(
                    title: 'Instagram',
                    subtitle: 'Photos & Reels',
                    assetPath: 'assets/images/instagram.png',
                    brandColor: const Color(0xFFE1306C),
                    onTap: () =>
                        provider.openSocialLink(context, provider.instagram),
                  ),
                  _SocialCard(
                    title: 'TikTok',
                    subtitle: 'Short Videos',
                    assetPath: 'assets/images/tiktok.png',
                    brandColor: const Color(0xFF000000),
                    onTap: () =>
                        provider.openSocialLink(context, provider.tiktok),
                  ),
                ],
              ),

              SizedBox(height: height * 0.04),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// 🟢 REUSABLE SOCIAL MEDIA CARD (Updated for PNGs & Clean Look)
// ─────────────────────────────────────────────
class _SocialCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String assetPath;
  final Color brandColor;
  final VoidCallback onTap;

  const _SocialCard({
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.brandColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = Responsive.mobileSize(context).width;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(width * 0.04),
        border: Border.all(color: AppColors.borderGrey.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: brandColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(width * 0.04),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(width * 0.04),
          splashColor: brandColor.withValues(alpha: 0.1),
          highlightColor: brandColor.withValues(alpha: 0.05),
          child: Padding(
            padding: EdgeInsets.all(width * 0.035),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ── Social Media Image (Replaced Icon) ──
                Image.asset(
                  assetPath,
                  width: width * 0.1,
                  height: width * 0.1,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: width * 0.03),

                // ── Titles ──
                Text(
                  title,
                  style: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary, // Clean professional text
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: width * 0.005),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: width * 0.026,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
