import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/providers/community/community_provider.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Agar main.dart mein registered nahi hai to provider yahan create hoga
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
              Text(
                'Community',
                style: TextStyle(
                  fontSize: width * 0.055,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: height * 0.008),
              Text(
                'Connect with Patient Welfare Society (PWS)®️',
                style: TextStyle(
                  fontSize: width * 0.032,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),

              SizedBox(height: height * 0.025),

              // ── PWS Professional Intro Card ──
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(width * 0.045),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryRed, Color(0xFF9B0C13)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(width * 0.04),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryRed.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.volunteer_activism_rounded,
                      color: Colors.white,
                      size: width * 0.09,
                    ),
                    SizedBox(height: height * 0.01),
                    Text(
                      'PWS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: width * 0.045,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    SizedBox(height: height * 0.008),
                    Text(
                      'Join our official platforms to stay updated with latest campaigns, blood drives, and welfare activities.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: width * 0.03,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: height * 0.03),

              // ── Section Title ──
              Text(
                'Our Social Platforms',
                style: TextStyle(
                  fontSize: width * 0.042,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: height * 0.015),

              // ── Social Media Grid (Safe Aspect Ratio: 1.02) ──
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: width * 0.03,
                crossAxisSpacing: width * 0.03,
                childAspectRatio: 1.02, // ✅ Safe aspect ratio (no overflow)
                children: [
                  _SocialCard(
                    title: 'WhatsApp',
                    subtitle: 'Join Channel',
                    icon: Icons.chat_bubble_rounded,
                    brandColor: const Color(0xFF25D366),
                    onTap: () =>
                        provider.openSocialLink(context, provider.whatsapp),
                  ),
                  _SocialCard(
                    title: 'Facebook',
                    subtitle: 'Official Page',
                    icon: Icons.facebook_rounded,
                    brandColor: const Color(0xFF1877F2),
                    onTap: () =>
                        provider.openSocialLink(context, provider.fbPage),
                  ),
                  _SocialCard(
                    title: 'FB Group',
                    subtitle: 'Community',
                    icon: Icons.groups_rounded,
                    brandColor: const Color(0xFF1877F2),
                    onTap: () =>
                        provider.openSocialLink(context, provider.fbGroup),
                  ),
                  _SocialCard(
                    title: 'YouTube',
                    subtitle: 'Watch Videos',
                    icon: Icons.play_circle_fill_rounded,
                    brandColor: const Color(0xFFFF0000),
                    onTap: () =>
                        provider.openSocialLink(context, provider.youtube),
                  ),
                  _SocialCard(
                    title: 'Instagram',
                    subtitle: 'Photos & Reels',
                    icon: Icons.camera_alt_rounded,
                    brandColor: const Color(0xFFE1306C),
                    onTap: () =>
                        provider.openSocialLink(context, provider.instagram),
                  ),
                  _SocialCard(
                    title: 'TikTok',
                    subtitle: 'Short Videos',
                    icon: Icons.music_note_rounded,
                    brandColor: const Color(0xFF000000),
                    onTap: () =>
                        provider.openSocialLink(context, provider.tiktok),
                  ),
                ],
              ),

              SizedBox(height: height * 0.03),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// 🟢 REUSABLE SOCIAL MEDIA CARD (Overflow-Proof)
// ─────────────────────────────────────────────
class _SocialCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color brandColor;
  final VoidCallback onTap;

  const _SocialCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.brandColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = Responsive.mobileSize(context).width;

    return Material(
      color: brandColor.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(width * 0.035),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(width * 0.035),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.035,
            vertical: width * 0.03,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: brandColor.withValues(alpha: 0.2)),
            borderRadius: BorderRadius.circular(width * 0.035),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Container
              Container(
                padding: EdgeInsets.all(width * 0.02),
                decoration: BoxDecoration(
                  color: brandColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: brandColor, size: width * 0.065),
              ),

              // Text Information
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: width * 0.036,
                      fontWeight: FontWeight.bold,
                      color: brandColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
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
            ],
          ),
        ),
      ),
    );
  }
}
