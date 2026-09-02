import 'package:blood_connect/constants/app_colors.dart';
import 'package:blood_connect/utils/responsive_helper.dart';
import 'package:blood_connect/widgets/custom_back_button.dart';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
// Shared models + base screen
// ─────────────────────────────────────────────

class InfoSection {
  final String? heading;
  final String body;

  const InfoSection({this.heading, required this.body});
}

class InfoContentScreen extends StatelessWidget {
  final String title;
  final List<InfoSection> sections;

  const InfoContentScreen({
    super.key,
    required this.title,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.mobileSize(context);
    final height = size.height;
    final width = size.width;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Responsive.maxContentWidth),
          child: SafeArea(
            child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.04,
                vertical: height * 0.01,
              ),
              child: Row(
                children: [
                  const CustomBackButton(),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: width * 0.048,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.1),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.05,
                  vertical: height * 0.01,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...sections.map((s) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: height * 0.025),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (s.heading != null) ...[
                              Text(
                                s.heading!,
                                style: TextStyle(
                                  fontSize: width * 0.04,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryRed,
                                ),
                              ),
                              SizedBox(height: height * 0.01),
                            ],
                            Text(
                              s.body,
                              style: TextStyle(
                                fontSize: width * 0.035,
                                height: 1.55,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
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
}

// ─────────────────────────────────────────────
// Pages
// ─────────────────────────────────────────────

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const InfoContentScreen(
      title: 'Privacy Policy',
      sections: [
        InfoSection(
          heading: '1. Introduction',
          body:
              'BloodConnect ("we", "our", or "us") respects your privacy. This Privacy Policy explains how we collect, use, and protect your information when you use our blood donation connection app.',
        ),
        InfoSection(
          heading: '2. Information We Collect',
          body:
              'We may collect your name, email address, phone number, blood group, age, gender, location, profile photo, and blood request details. This information helps match donors with people in need.',
        ),
        InfoSection(
          heading: '3. How We Use Your Information',
          body:
              'Your data is used to create and manage your account, show blood requests, help others contact you for donation (when you choose), improve the app, and send important service-related notices.',
        ),
        InfoSection(
          heading: '4. Sharing of Information',
          body:
              'We do not sell your personal data. Limited profile details (such as name, blood group, location, and phone) may be visible to other logged-in users so they can respond to blood requests. We may share data only if required by law.',
        ),
        InfoSection(
          heading: '5. Data Security',
          body:
              'We use Firebase Authentication and secure cloud services to protect your account. However, no method of transmission over the internet is 100% secure. Please keep your password confidential.',
        ),
        InfoSection(
          heading: '6. Your Choices',
          body:
              'You can update or delete profile information from Edit Profile. You may stop appearing as available by updating your donor availability settings (when enabled). You can request account deletion by contacting support.',
        ),
        InfoSection(
          heading: '7. Contact Us',
          body:
              'If you have questions about this Privacy Policy, contact us at support@bloodconnect.app.',
        ),
      ],
    );
  }
}

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const InfoContentScreen(
      title: 'Terms & Conditions',
      sections: [
        InfoSection(
          heading: '1. Acceptance of Terms',
          body:
              'By creating an account or using BloodConnect, you agree to these Terms & Conditions. If you do not agree, please do not use the app.',
        ),
        InfoSection(
          heading: '2. What BloodConnect Is',
          body:
              'BloodConnect is a platform that helps connect people who need blood with voluntary donors. We do not provide medical services, hospitals, blood banks, or guaranteed donations.',
        ),
        InfoSection(
          heading: '3. Eligibility',
          body:
              'You must be at least 18 years old to register as a donor. You agree to provide accurate personal and medical-related information (such as blood group). Misuse of the platform is strictly prohibited.',
        ),
        InfoSection(
          heading: '4. User Responsibilities',
          body:
              'You are responsible for the accuracy of your requests and profile. Do not post fake blood requests, harass other users, or use the app for illegal purposes. Always follow medical advice from qualified professionals before donating blood.',
        ),
        InfoSection(
          heading: '5. No Liability for Outcomes',
          body:
              'BloodConnect is not responsible for the success or failure of finding a donor, the quality of medical care, or any interaction between users outside the app. Users communicate and meet at their own risk.',
        ),
        InfoSection(
          heading: '6. Account Suspension',
          body:
              'We may suspend or terminate accounts that violate these terms, post false information, or harm the community.',
        ),
        InfoSection(
          heading: '7. Changes to Terms',
          body:
              'We may update these Terms from time to time. Continued use of the app means you accept the updated terms.',
        ),
        InfoSection(
          heading: '8. Contact',
          body:
              'For questions about these Terms, email support@bloodconnect.app.',
        ),
      ],
    );
  }
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const InfoContentScreen(
      title: 'Help & Support',
      sections: [
        InfoSection(
          heading: 'How can I create a blood request?',
          body:
              'Go to the Requests tab and tap the + button, or open Home → Request Blood. Fill blood group, hospital, location, units, and optionally mark Urgent, then submit.',
        ),
        InfoSection(
          heading: 'Where do I see my own requests?',
          body:
              'Open the Requests tab. You will only see requests created by your account. You can cancel a request using the Cancel button on the card.',
        ),
        InfoSection(
          heading: 'How do I help someone else?',
          body:
              'Open Find Donors to see blood requests from other users. Filter by All, Urgent, or Normal. Use the call option if a phone number is available.',
        ),
        InfoSection(
          heading: 'Why is Home showing urgent requests?',
          body:
              'Home → Urgent Requests shows urgent needs posted by other users so you can respond quickly. Tap View All to open the full list.',
        ),
        InfoSection(
          heading: 'I forgot my password',
          body:
              'On the Login screen, tap Forgot Password, enter your email, and we will send a reset link to your inbox (check spam too).',
        ),
        InfoSection(
          heading: 'How do I update my profile?',
          body:
              'Go to Profile → Personal Information (or View Profile → Edit Profile). You can update name, phone, age, gender, blood group, location, and photo.',
        ),
        InfoSection(
          heading: 'Still need help?',
          body:
              'Email us at support@bloodconnect.app\nWe usually respond within 24–48 hours.',
        ),
      ],
    );
  }
}

class AboutBloodConnectScreen extends StatelessWidget {
  const AboutBloodConnectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const InfoContentScreen(
      title: 'About BloodConnect',
      sections: [
        InfoSection(
          heading: 'Our Mission',
          body:
              'BloodConnect exists to make blood donation faster and more human. When every minute matters, we help patients and families reach willing donors nearby.',
        ),
        InfoSection(
          heading: 'What We Do',
          body:
              '• Let users post blood requests (normal or urgent)\n'
              '• Show open requests to other community members\n'
              '• Help donors manage their profile (blood group, location, contact)\n'
              '• Keep your own requests private to your account list',
        ),
        InfoSection(
          heading: 'Our Promise',
          body:
              'Be a donor. Be someone’s hope.\n\n'
              'We are a connection platform — not a hospital or blood bank. Always donate under proper medical guidance.',
        ),
        InfoSection(
          heading: 'Version',
          body: 'BloodConnect v1.0.0\nBuilt with care for life-saving moments.',
        ),
        InfoSection(
          heading: 'Contact',
          body:
              'support@bloodconnect.app\nThank you for being part of this community.',
        ),
      ],
    );
  }
}
