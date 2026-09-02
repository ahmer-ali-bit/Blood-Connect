import 'package:blood_connect/services/donation_services.dart';
import 'package:blood_connect/services/notification_service.dart'; // 🟢 Added this import
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class RequestService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String collection = 'blood_requests';

  static String? get _uid => _auth.currentUser?.uid;

  // ─────────────────────────────────────────────
  // 🟢 CREATE REQUEST (With History + Notification)
  // ─────────────────────────────────────────────
  static Future<void> createRequest({
    required String bloodGroup,
    required String hospitalName,
    required String location,
    required String units,
    String note = '',
    bool isUrgent = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw 'Please login to create a request.';

    String requesterName = user.displayName ?? 'User';
    String requesterPhone = user.phoneNumber ?? '';

    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        final data = userDoc.data()!;
        requesterName = data['name']?.toString() ?? requesterName;
        requesterPhone = data['phone']?.toString() ?? requesterPhone;
      }
    } catch (e) {
      debugPrint('Profile fetch skip: $e');
    }

    // 1. Create Request
    final docRef = await _firestore.collection(collection).add({
      'bloodGroup': bloodGroup,
      'hospitalName': hospitalName.trim(),
      'location': location.trim(),
      'units': units,
      'note': note.trim(),
      'isUrgent': isUrgent,
      'status': 'open',
      'requesterId': user.uid,
      'requesterName': requesterName,
      'requesterPhone': requesterPhone,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 2. Auto Add to User's Donation History
    try {
      await DonationService.addFromRequest(
        requestId: docRef.id,
        bloodGroup: bloodGroup,
        hospitalName: hospitalName,
        units: units,
        location: location,
        isUrgent: isUrgent,
      );
    } catch (e) {
      debugPrint('Auto donation history add failed: $e');
    }

    // 3. 🟢 Auto Bhejein Sabhi Dusre Users Ko Notifications
    try {
      await NotificationService.notifyOthersAboutNewRequest(
        bloodGroup: bloodGroup,
        hospitalName: hospitalName.trim(),
        isUrgent: isUrgent,
        requesterName: requesterName,
      );
    } catch (e) {
      debugPrint('Auto notify others failed: $e');
    }
  }

  // ─────────────────────────────────────────────
  // 🟢 CANCEL REQUEST
  // ─────────────────────────────────────────────
  static Future<void> cancelRequest(String requestId) async {
    final uid = _uid;
    if (uid == null) throw 'Please login first.';

    final docRef = _firestore.collection(collection).doc(requestId);
    final snap = await docRef.get();

    if (!snap.exists) throw 'Request not found.';

    final data = snap.data()!;
    if (data['requesterId']?.toString() != uid) {
      throw 'You can only cancel your own requests.';
    }

    // 1. Completely delete the request
    await docRef.delete();

    // 2. Delete from linked history
    try {
      await DonationService.deleteByRequestId(requestId);
    } catch (e) {
      debugPrint('Auto donation delete failed: $e');
    }
  }

  // ─────────────────────────────────────────────
  // MY REQUESTS (LOGOUT SAFE STREAM)
  // ─────────────────────────────────────────────
  static Stream<List<Map<String, dynamic>>> streamMyRequests() async* {
    final uid = _uid;
    if (uid == null) {
      yield [];
      return;
    }

    try {
      await for (final snapshot
          in _firestore
              .collection(collection)
              .where('requesterId', isEqualTo: uid)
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
            if ((data['status']?.toString() ?? 'open') != 'open') continue;
            list.add(data);
          } catch (_) {}
        }
        _sortNewestFirst(list);
        yield list;
      }
    } catch (e) {
      debugPrint('streamMyRequests caught logout exception safely: $e');
      yield [];
    }
  }

  // ─────────────────────────────────────────────
  // OTHERS' REQUESTS (LOGOUT SAFE STREAM)
  // ─────────────────────────────────────────────
  static Stream<List<Map<String, dynamic>>> streamOthersRequests() async* {
    final uid = _uid;
    if (uid == null) {
      yield [];
      return;
    }

    try {
      await for (final snapshot
          in _firestore.collection(collection).snapshots()) {
        if (_auth.currentUser == null) {
          yield [];
          break;
        }

        final list = <Map<String, dynamic>>[];
        for (final doc in snapshot.docs) {
          try {
            final data = Map<String, dynamic>.from(doc.data());
            data['id'] = doc.id;

            if ((data['status']?.toString() ?? 'open') != 'open') continue;
            if ((data['requesterId']?.toString() ?? '') == uid) continue;

            list.add(data);
          } catch (_) {}
        }
        _sortNewestFirst(list);
        yield list;
      }
    } catch (e) {
      debugPrint('streamOthersRequests caught logout exception safely: $e');
      yield [];
    }
  }

  static void _sortNewestFirst(List<Map<String, dynamic>> list) {
    list.sort((a, b) {
      final ta = a['createdAt'];
      final tb = b['createdAt'];
      if (ta is Timestamp && tb is Timestamp) return tb.compareTo(ta);
      return 0;
    });
  }
}
