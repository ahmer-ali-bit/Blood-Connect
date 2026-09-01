import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class DonationService {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static const String collection = 'donations';

  static String? get _uid => _auth.currentUser?.uid;

  /// Create Request ke sath auto history
  static Future<void> addFromRequest({
    required String requestId,
    required String bloodGroup,
    required String hospitalName,
    required String units,
    required String location,
    required bool isUrgent,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw 'Please login first.';

    final date = DateTime.now();
    final dateStr = DateFormat('dd MMM yyyy').format(date);

    await _firestore.collection(collection).add({
      'userId': user.uid,
      'requestId': requestId,
      'hospitalName': hospitalName.trim(),
      'units': units.trim(),
      'bloodGroup': bloodGroup.trim(),
      'location': location.trim(),
      'isUrgent': isUrgent,
      'donationDate': dateStr,
      'donationTimestamp': Timestamp.fromDate(date),
      'createdAt': FieldValue.serverTimestamp(),
    });

    try {
      final userRef = _firestore.collection('users').doc(user.uid);
      final snap = await userRef.get();
      int total = 0;
      if (snap.exists) {
        final raw = snap.data()?['totalDonations']?.toString() ?? '0';
        total = int.tryParse(raw.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      }
      total += 1;

      await userRef.set({
        'lastDonation': dateStr,
        'totalDonations': '$total Times',
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Profile counter update skip: $e');
    }
  }

  /// Cancel request → history se delete
  static Future<void> deleteByRequestId(String requestId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final query = await _firestore
          .collection(collection)
          .where('requestId', isEqualTo: requestId)
          .where('userId', isEqualTo: user.uid)
          .get();

      for (final doc in query.docs) {
        await doc.reference.delete();
      }

      try {
        final userRef = _firestore.collection('users').doc(user.uid);
        final snap = await userRef.get();
        if (snap.exists) {
          final raw = snap.data()?['totalDonations']?.toString() ?? '0';
          int total = int.tryParse(raw.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
          if (total > 0) total -= 1;
          await userRef.set({
            'totalDonations': '$total Times',
          }, SetOptions(merge: true));
        }
      } catch (_) {}
    } catch (e) {
      debugPrint('deleteByRequestId error: $e');
    }
  }

  /// Kisi bhi user ki history (own + donor profile)
  static Stream<List<Map<String, dynamic>>> streamDonationsByUser(
    String userId,
  ) async* {
    if (userId.isEmpty) {
      yield [];
      return;
    }

    if (_auth.currentUser == null) {
      yield [];
      return;
    }

    try {
      await for (final snapshot
          in _firestore
              .collection(collection)
              .where('userId', isEqualTo: userId)
              .snapshots()) {
        if (_auth.currentUser == null) {
          yield [];
          break;
        }

        final list = <Map<String, dynamic>>[];
        for (final doc in snapshot.docs) {
          try {
            final data = Map<String, dynamic>.from(doc.data());
            data['id'] = doc.id;
            list.add(data);
          } catch (_) {}
        }

        list.sort((a, b) {
          final ta = a['donationTimestamp'] ?? a['createdAt'];
          final tb = b['donationTimestamp'] ?? b['createdAt'];
          if (ta is Timestamp && tb is Timestamp) {
            return tb.compareTo(ta);
          }
          return 0;
        });

        yield list;
      }
    } catch (e) {
      debugPrint('streamDonationsByUser error: $e');
      // empty yield — UI crash nahi
      yield [];
    }
  }
}
