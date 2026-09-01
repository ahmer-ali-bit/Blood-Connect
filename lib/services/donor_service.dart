import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class DonorService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// LOGOUT SAFE STREAM FOR DONORS
  static Stream<List<Map<String, String>>> streamDonors() async* {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      yield [];
      return;
    }

    final currentUid = currentUser.uid;

    try {
      await for (final snapshot in _firestore.collection('users').snapshots()) {
        if (_auth.currentUser == null) {
          yield [];
          break;
        }

        final list = <Map<String, String>>[];

        for (final doc in snapshot.docs) {
          final data = doc.data();
          final uid = data['uid']?.toString() ?? doc.id;

          if (uid == currentUid) continue;

          final bool isAvailable = data['isAvailableAsDonor'] ?? true;
          if (!isAvailable) continue;

          list.add({
            'id': uid,
            'name': data['name']?.toString() ?? 'Donor',
            'bloodGroup': data['bloodGroup']?.toString() ?? 'O+',
            'distance': data['location']?.toString().isNotEmpty == true
                ? data['location'].toString()
                : 'Location not set',
            'status': 'Available',
            'phone': data['phone']?.toString() ?? '',
            'email': data['email']?.toString() ?? '',
            'age': data['age']?.toString() ?? '18',
            'gender': data['gender']?.toString() ?? 'Not specified',
            'lastDonation': data['lastDonation']?.toString() ?? 'Never',
            'totalDonations': data['totalDonations']?.toString() ?? '0 Times',
            'donorSince': data['donorSince']?.toString() ?? '2024',
            'location': data['location']?.toString() ?? 'Pakistan',
            'image': data['image']?.toString() ?? '',
          });
        }

        yield list;
      }
    } catch (e) {
      debugPrint('streamDonors caught logout exception safely: $e');
      yield [];
    }
  }
}
