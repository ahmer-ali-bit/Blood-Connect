import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class BannerService {
  BannerService._();

  static final _firestore = FirebaseFirestore.instance;
  static const String _collection = 'app_config';
  static const String _docId = 'home_banner';

  static Stream<String?> bannerStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream.value(null);

    return _firestore
        .collection(_collection)
        .doc(_docId)
        .snapshots()
        .map((snap) {
          if (!snap.exists) return null;
          final data = snap.data();
          if (data == null) return null;
          final image = (data['image'] as String?)?.trim() ?? '';
          if (image.isEmpty) return null;
          return image;
        })
        .handleError((error) {
          debugPrint('BannerService stream error: $error');
        });
  }

  static Future<void> uploadBanner(String base64Image) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not logged in');

    await _firestore.collection(_collection).doc(_docId).set({
      'image': base64Image,
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': user.uid,
    }, SetOptions(merge: true));
  }

  static Future<void> removeBanner() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not logged in');

    await _firestore.collection(_collection).doc(_docId).set({
      'image': '',
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': user.uid,
    }, SetOptions(merge: true));
  }
}
