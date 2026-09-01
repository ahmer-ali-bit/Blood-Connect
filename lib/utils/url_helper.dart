import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlHelper {
  UrlHelper._();

  /// Opens native phone dialer with pre-filled number
  static Future<void> makePhoneCall(
    BuildContext context,
    String? phoneNumber,
  ) async {
    if (phoneNumber == null || phoneNumber.trim().isEmpty) {
      _showSnackBar(context, 'Phone number is not available.', Colors.orange);
      return;
    }

    // Clean space, dashes, or brackets (+92 300 1234567 -> +923001234567)
    final String cleanNumber = phoneNumber.trim().replaceAll(
      RegExp(r'\s+'),
      '',
    );
    final Uri launchUri = Uri(scheme: 'tel', path: cleanNumber);

    try {
      final bool canLaunch = await canLaunchUrl(launchUri);
      if (canLaunch) {
        await launchUrl(launchUri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback attempt
        final bool launched = await launchUrl(
          launchUri,
          mode: LaunchMode.externalApplication,
        );

        if (!launched && context.mounted) {
          _showSnackBar(
            context,
            'Could not open dialer for $phoneNumber',
            Colors.red,
          );
        }
      }
    } catch (e) {
      if (!context.mounted) return;
      _showSnackBar(context, 'Failed to make call: $e', Colors.red);
    }
  }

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
