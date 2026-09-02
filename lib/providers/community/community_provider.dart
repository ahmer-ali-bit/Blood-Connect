import 'package:blood_connect/utils/url_helper.dart';
import 'package:flutter/material.dart';

class CommunityProvider extends ChangeNotifier {
  // 🟢 PWS Lodhran Real Social Media Links
  final String fbPage = 'https://www.facebook.com/share/14g6ov63oUZ/';
  final String fbGroup = 'https://www.facebook.com/share/g/1JYwJdY5oa/';
  final String instagram =
      'https://www.instagram.com/patient_welfare_society_reg?igsh=eHRzdHJhcW5idmx5';
  final String tiktok =
      'https://www.tiktok.com/@pws11220?_r=1&_t=ZS-97pNSic61vJ';
  final String youtube = 'https://www.youtube.com/@pwspakistan4757';
  final String whatsapp =
      'https://whatsapp.com/channel/0029Vaek44eBKfhwdUTqvO0O';

  /// Link open karne ka universal function
  Future<void> openSocialLink(BuildContext context, String url) async {
    await UrlHelper.openUrl(context, url);
  }
}
