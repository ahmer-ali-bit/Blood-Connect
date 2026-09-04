import 'package:blood_connect/services/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class PatientService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String collection = 'patient_requests';

  static String? get _uid => _auth.currentUser?.uid;

  // ─────────────────────────────────────────────
  // 📝 CREATE PATIENT REQUEST
  // ─────────────────────────────────────────────
  static Future<void> createPatientRequest({
    required String bloodGroup,
    required String patientName,
    required String hospitalName,
    required String disease,
    required String gender,
    required String location,
    required String units,
    required String contactPhone,
    required String whatsappPhone,
    bool isUrgent = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw 'Please login to create a patient request.';

    String requesterName = user.displayName ?? 'User';

    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        final data = userDoc.data()!;
        requesterName = data['name']?.toString() ?? requesterName;
      }
    } catch (e) {
      debugPrint('Profile name fetch skipped: $e');
    }

    await _firestore.collection(collection).add({
      'bloodGroup': bloodGroup,
      'patientName': patientName.trim(),
      'hospitalName': hospitalName.trim(),
      'disease': disease.trim(),
      'gender': gender,
      'location': location.trim(),
      'units': units,
      'contactPhone': contactPhone.trim(),
      'whatsappPhone': whatsappPhone.trim(),
      'isUrgent': isUrgent,
      'status': 'pending',
      'clearedAt': null,
      'requesterId': user.uid,
      'requesterName': requesterName,
      'createdAt': FieldValue.serverTimestamp(),
    });

    try {
      await NotificationService.notifyAdminsAboutPatientRequest(
        patientName: patientName.trim(),
        bloodGroup: bloodGroup,
        hospitalName: hospitalName.trim(),
        isUrgent: isUrgent,
        requesterName: requesterName,
      );
    } catch (e) {
      debugPrint('Notify admins failed: $e');
    }
  }

  // ─────────────────────────────────────────────
  // ✅ MARK AS CLEARED
  // ─────────────────────────────────────────────
  static Future<void> markAsCleared(String requestId) async {
    final user = _auth.currentUser;
    if (user == null) throw 'Please login first.';

    final docRef = _firestore.collection(collection).doc(requestId);
    final snap = await docRef.get();

    if (!snap.exists) throw 'Patient request not found.';

    final data = snap.data()!;

    await docRef.update({
      'status': 'cleared',
      'clearedAt': FieldValue.serverTimestamp(),
      'clearedBy': user.uid,
    });

    try {
      final requesterId = data['requesterId']?.toString() ?? '';
      final patientName = data['patientName']?.toString() ?? 'Patient';
      final bloodGroup = data['bloodGroup']?.toString() ?? '';

      if (requesterId.isNotEmpty && requesterId != user.uid) {
        await NotificationService.createNotification(
          targetUserId: requesterId,
          title: '✅ Patient Request Cleared',
          subtitle:
              'Your patient request for $patientName ($bloodGroup) has been accepted and cleared by admin.',
          type: 'success',
        );
      }
    } catch (e) {
      debugPrint('Notify requester about cleared failed: $e');
    }
  }

  // ─────────────────────────────────────────────
  // ❌ CANCEL PATIENT REQUEST
  // ─────────────────────────────────────────────
  static Future<void> cancelPatientRequest(String requestId) async {
    final uid = _uid;
    if (uid == null) throw 'Please login first.';

    final docRef = _firestore.collection(collection).doc(requestId);
    final snap = await docRef.get();

    if (!snap.exists) throw 'Patient request not found.';

    final data = snap.data()!;
    if (data['requesterId']?.toString() != uid) {
      throw 'You can only cancel your own patient requests.';
    }

    await docRef.delete();

    try {
      final notifSnap = await _firestore
          .collection('notifications')
          .where('patientRequestId', isEqualTo: requestId)
          .get();

      for (final notifDoc in notifSnap.docs) {
        await notifDoc.reference.delete();
      }
    } catch (e) {
      debugPrint('Notifications delete skipped: $e');
    }
  }

  // streamMyPatientRequestsByStatus
  static Stream<List<Map<String, dynamic>>> streamMyPatientRequestsByStatus(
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
      yield [];
    }
  }

  // streamAllPatientRequestsByStatus
  static Stream<List<Map<String, dynamic>>> streamAllPatientRequestsByStatus(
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
      yield [];
    }
  }

  // ─────────────────────────────────────────────
  // 📊 STREAM: PENDING PATIENT COUNT (Actual Total)
  // ✅ UPDATED: Removed 'status' filter to count lifetime total requests (Pending + Cleared)
  // ─────────────────────────────────────────────
  static Stream<int> streamPendingPatientCount() async* {
    if (_auth.currentUser == null) {
      yield 0;
      return;
    }
    try {
      // ✅ Removed status filter to count ALL patient requests in database
      await for (final snapshot
          in _firestore.collection(collection).snapshots()) {
        if (_auth.currentUser == null) {
          yield 0;
          break;
        }
        yield snapshot.docs.length;
      }
    } catch (e) {
      debugPrint('streamPendingPatientCount error: $e');
      yield 0;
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
