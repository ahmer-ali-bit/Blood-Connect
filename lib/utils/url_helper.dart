import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlHelper {
  // 📞 1. Phone Call
  static Future<void> makePhoneCall(
    BuildContext context,
    String? phoneNumber,
  ) async {
    if (phoneNumber == null || phoneNumber.trim().isEmpty) {
      if (context.mounted) {
        _showSnackBar(context, 'Phone number not available', Colors.orange);
      }
      return;
    }

    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber.trim());
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        if (context.mounted) {
          _showSnackBar(context, 'Could not open phone dialer', Colors.red);
        }
      }
    } catch (e) {
      if (context.mounted) {
        _showSnackBar(context, 'Failed to make call: $e', Colors.red);
      }
    }
  }

  // 🌐 2. Open URL / Social Media Links
  static Future<void> openUrl(BuildContext context, String url) async {
    if (url.trim().isEmpty) return;

    final Uri uri = Uri.parse(url.trim());
    try {
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (context.mounted) {
        _showSnackBar(context, 'Could not open link', Colors.red);
      }
    }
  }

  // 📧 3. Send Email (✅ Added)
  static Future<void> sendEmail(BuildContext context, String email) async {
    if (email.trim().isEmpty) return;

    final Uri emailUri = Uri(scheme: 'mailto', path: email.trim());

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        if (context.mounted) {
          _showSnackBar(context, 'No email app found on device', Colors.orange);
        }
      }
    } catch (e) {
      if (context.mounted) {
        _showSnackBar(context, 'Failed to open email app: $e', Colors.red);
      }
    }
  }

  // Helper method for SnackBar messages
  static void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
