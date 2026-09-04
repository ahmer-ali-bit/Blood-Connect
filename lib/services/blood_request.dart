import 'package:blood_connect/services/donation_services.dart';
import 'package:blood_connect/services/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class RequestService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String collection = 'blood_requests';

  static String? get _uid => _auth.currentUser?.uid;

  // ─────────────────────────────────────────────
  // 📝 CREATE REQUEST (Default status is now pending)
  // ─────────────────────────────────────────────
  static Future<void> createRequest({
    required String bloodGroup,
    required String location,
    required String units,
    required String contactPhone,
    required String whatsappPhone,
    String hospitalName = '',
    String note = '',
    bool isUrgent = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw 'Please login to create a request.';

    String requesterName = user.displayName ?? 'User';

    // 1. User profile mein contact number sync karo
    try {
      await _firestore.collection('users').doc(user.uid).update({
        'phone': contactPhone.trim(),
      });
    } catch (e) {
      debugPrint('Profile phone update skipped: $e');
    }

    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        final data = userDoc.data()!;
        requesterName = data['name']?.toString() ?? requesterName;
      }
    } catch (e) {
      debugPrint('Profile name fetch skipped: $e');
    }

    // 2. Firestore collection mein blood request add karo
    final docRef = await _firestore.collection(collection).add({
      'bloodGroup': bloodGroup,
      'location': location.trim(),
      'units': units,
      'hospitalName': hospitalName.trim(),
      'note': note.trim(),
      'isUrgent': isUrgent,
      'status': 'pending', // ✅ Default status is now pending
      'donatedAt': null,
      'requesterId': user.uid,
      'requesterName': requesterName,
      'requesterPhone': contactPhone.trim(),
      'whatsappPhone': whatsappPhone.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 3. Donation history update
    try {
      await DonationService.addFromRequest(
        requestId: docRef.id,
        bloodGroup: bloodGroup,
        hospitalName: hospitalName.isNotEmpty ? hospitalName : location,
        units: units,
        location: location,
        isUrgent: isUrgent,
      );
    } catch (e) {
      debugPrint('Auto donation history add failed: $e');
    }

    // 4. Notify other users
    try {
      await NotificationService.notifyOthersAboutNewRequest(
        bloodGroup: bloodGroup,
        hospitalName: location.trim(),
        isUrgent: isUrgent,
        requesterName: requesterName,
      );
    } catch (e) {
      debugPrint('Auto notify others failed: $e');
    }
  }

  // ─────────────────────────────────────────────
  // ✅ MARK AS DONATED (Admin Action)
  // ─────────────────────────────────────────────
  static Future<void> markAsDonated(String requestId) async {
    final user = _auth.currentUser;
    if (user == null) throw 'Please login first.';

    final docRef = _firestore.collection(collection).doc(requestId);
    final snap = await docRef.get();

    if (!snap.exists) throw 'Blood request not found.';

    final data = snap.data()!;

    // Status update to donated
    await docRef.update({
      'status': 'donated',
      'donatedAt': FieldValue.serverTimestamp(),
      'donatedBy': user.uid,
    });

    // ✅ Notify the requester that their blood request is fulfilled
    try {
      final requesterId = data['requesterId']?.toString() ?? '';
      final bloodGroup = data['bloodGroup']?.toString() ?? '';

      if (requesterId.isNotEmpty && requesterId != user.uid) {
        await NotificationService.createNotification(
          targetUserId: requesterId,
          title: '🎉 Blood Request Fulfilled',
          subtitle:
              'Your blood request for $bloodGroup has been successfully fulfilled and marked as donated!',
          type: 'success',
        );
      }
    } catch (e) {
      debugPrint('Notify requester about donated failed: $e');
    }
  }

  // ─────────────────────────────────────────────
  // 🔍 GET USER PROFILE PHONE
  // ─────────────────────────────────────────────
  static Future<String> getUserProfilePhone() async {
    final user = _auth.currentUser;
    if (user == null) return '';

    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        final data = userDoc.data()!;
        return data['phone']?.toString().trim() ?? '';
      }
    } catch (e) {
      debugPrint('getUserProfilePhone error: $e');
    }
    return '';
  }

  // ─────────────────────────────────────────────
  // ❌ CANCEL REQUEST - COMPLETE CLEANUP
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

    // 1. Delete blood request from Firestore
    await docRef.delete();
    debugPrint('✅ Blood request deleted: $requestId');

    // 2. Delete related donation history entry
    try {
      await DonationService.deleteByRequestId(requestId);
      debugPrint('✅ Related donation history deleted');
    } catch (e) {
      debugPrint('Donation delete failed: $e');
    }

    // 3. Delete related notifications from all users
    try {
      final notifSnap = await _firestore
          .collection('notifications')
          .where('requestId', isEqualTo: requestId)
          .get();

      for (final notifDoc in notifSnap.docs) {
        await notifDoc.reference.delete();
      }
      debugPrint('✅ Related notifications deleted (${notifSnap.docs.length})');
    } catch (e) {
      debugPrint('Notifications delete skipped: $e');
    }
  }

  // ─────────────────────────────────────────────
  // 📥 STREAM MY REQUESTS BY STATUS (Normal Users)
  // ─────────────────────────────────────────────
  static Stream<List<Map<String, dynamic>>> streamMyRequestsByStatus(
    String status,
  ) async* {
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
              .where('status', isEqualTo: status)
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
        _sortNewestFirst(list);
        yield list;
      }
    } catch (e) {
      debugPrint('streamMyRequestsByStatus error: $e');
      yield [];
    }
  }

  // ─────────────────────────────────────────────
  // 📥 STREAM ALL REQUESTS BY STATUS (Admin/Volunteer)
  // ─────────────────────────────────────────────
  static Stream<List<Map<String, dynamic>>> streamAllRequestsByStatus(
    String status,
  ) async* {
    if (_auth.currentUser == null) {
      yield [];
      return;
    }

    try {
      await for (final snapshot
          in _firestore
              .collection(collection)
              .where('status', isEqualTo: status)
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
        _sortNewestFirst(list);
        yield list;
      }
    } catch (e) {
      debugPrint('streamAllRequestsByStatus error: $e');
      yield [];
    }
  }

  // ─────────────────────────────────────────────
  // 📥 STREAM OTHERS REQUESTS (Pending only for Find Donors)
  // ─────────────────────────────────────────────
  static Stream<List<Map<String, dynamic>>> streamOthersRequests() async* {
    final uid = _uid;
    if (uid == null) {
      yield [];
      return;
    }

    try {
      await for (final snapshot
          in _firestore
              .collection(collection)
              .where(
                'status',
                isEqualTo: 'pending',
              ) // ✅ Only pending show honge Find Donors tab par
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

            if ((data['requesterId']?.toString() ?? '') == uid) continue;

            list.add(data);
          } catch (_) {}
        }
        _sortNewestFirst(list);
        yield list;
      }
    } catch (e) {
      debugPrint('streamOthersRequests error: $e');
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
