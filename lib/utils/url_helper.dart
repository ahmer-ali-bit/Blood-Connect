import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlHelper {
  UrlHelper._();

  /// 📞 Phone Dialer Open Karega
  static Future<void> makePhoneCall(
    BuildContext context,
    String? phoneNumber,
  ) async {
    if (phoneNumber == null || phoneNumber.trim().isEmpty) {
      _showSnackBar(context, 'Phone number is not available.', Colors.orange);
      return;
    }

    final String cleanNumber = phoneNumber.trim().replaceAll(
      RegExp(r'[\s\-\(\)]+'),
      '',
    );
    final Uri launchUri = Uri(scheme: 'tel', path: cleanNumber);

    try {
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
    } catch (e) {
      if (!context.mounted) return;
      _showSnackBar(context, 'Failed to make call: $e', Colors.red);
    }
  }

  /// 🌐 🟢 NEW: Website ya Social App Open Karega
  static Future<void> openUrl(BuildContext context, String urlString) async {
    if (urlString.trim().isEmpty) return;

    final Uri uri = Uri.parse(urlString.trim());
    try {
      // externalApplication se link browser ya real app (FB/YT) mein khulega
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context.mounted) {
        _showSnackBar(context, 'Could not open link.', Colors.red);
      }
    } catch (e) {
      if (context.mounted) {
        _showSnackBar(context, 'Failed to open link: $e', Colors.red);
      }
    }
  }

  static void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
