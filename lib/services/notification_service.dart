import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  static const String collection = 'notifications';

  static Future<void> createNotification({
    required String targetUserId,
    required String title,
    required String subtitle,
    required String type,
  }) async {
    if (targetUserId.isEmpty) return;
    try {
      await _firestore.collection(collection).add({
        'userId': targetUserId,
        'title': title,
        'subtitle': subtitle,
        'type': type,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('createNotification error: $e');
    }
  }

  static Future<void> notifyOthersAboutNewRequest({
    required String bloodGroup,
    required String hospitalName,
    required bool isUrgent,
    required String requesterName,
  }) async {
    final me = _auth.currentUser;
    if (me == null) return;

    try {
      final usersSnap = await _firestore.collection('users').get();
      final batch = _firestore.batch();
      int count = 0;

      final title = isUrgent
          ? '🚨 Urgent: $bloodGroup blood needed'
          : '🩸 New blood request: $bloodGroup';
      final subtitle = '$requesterName needs $bloodGroup at $hospitalName';

      for (final doc in usersSnap.docs) {
        final data = doc.data();
        final uid = data['uid']?.toString() ?? doc.id;

        if (uid.isEmpty || uid == me.uid) continue;

        final available = data['isAvailableAsDonor'];
        if (available == false) continue;

        final ref = _firestore.collection(collection).doc();
        batch.set(ref, {
          'userId': uid,
          'title': title,
          'subtitle': subtitle,
          'type': isUrgent ? 'urgent' : 'info',
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
          'bloodGroup': bloodGroup,
          'hospitalName': hospitalName,
        });
        count++;
        if (count >= 450) break;
      }

      if (count > 0) {
        await batch.commit();
        debugPrint('✅ Notified $count users');
      }
    } catch (e) {
      debugPrint('notifyOthers error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════
  // 🆕 NEW: NOTIFY ADMINS/VOLUNTEERS ABOUT PATIENT REQUEST
  // ═══════════════════════════════════════════════════════
  static Future<void> notifyAdminsAboutPatientRequest({
    required String patientName,
    required String bloodGroup,
    required String hospitalName,
    required bool isUrgent,
    required String requesterName,
    String? patientRequestId,
  }) async {
    final me = _auth.currentUser;
    if (me == null) return;

    try {
      // Sirf admin aur volunteer users fetch karo
      final usersSnap = await _firestore
          .collection('users')
          .where('role', whereIn: ['admin', 'volunteer'])
          .get();

      final batch = _firestore.batch();
      int count = 0;

      final title = isUrgent
          ? '🚨 Urgent Patient: $bloodGroup Blood Required'
          : '🏥 New Patient Request: $bloodGroup';
      final subtitle =
          'Patient $patientName needs $bloodGroup blood at $hospitalName';

      for (final doc in usersSnap.docs) {
        final data = doc.data();
        final uid = data['uid']?.toString() ?? doc.id;
        if (uid.isEmpty || uid == me.uid) continue;

        final ref = _firestore.collection(collection).doc();
        batch.set(ref, {
          'userId': uid,
          'title': title,
          'subtitle': subtitle,
          'type': isUrgent ? 'urgent' : 'info',
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
          'patientName': patientName,
          'bloodGroup': bloodGroup,
          'hospitalName': hospitalName,
          'patientRequestId': patientRequestId ?? '',
        });
        count++;
        if (count >= 450) break;
      }

      if (count > 0) {
        await batch.commit();
        debugPrint('✅ Notified $count admins/volunteers about patient');
      }
    } catch (e) {
      debugPrint('notifyAdminsAboutPatientRequest error: $e');
    }
  }

  static Stream<List<Map<String, dynamic>>> streamMyNotifications() async* {
    final user = _auth.currentUser;
    if (user == null) {
      yield [];
      return;
    }

    try {
      await for (final snapshot
          in _firestore
              .collection(collection)
              .where('userId', isEqualTo: user.uid)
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
          final ta = a['createdAt'];
          final tb = b['createdAt'];
          if (ta is Timestamp && tb is Timestamp) return tb.compareTo(ta);
          return 0;
        });

        yield list;
      }
    } catch (e) {
      debugPrint('streamMyNotifications: $e');
      yield [];
    }
  }

  static Future<void> markAsRead(String notifId) async {
    try {
      await _firestore.collection(collection).doc(notifId).update({
        'isRead': true,
      });
    } catch (_) {}
  }

  static Future<void> markAllAsRead() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final query = await _firestore
          .collection(collection)
          .where('userId', isEqualTo: user.uid)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (final doc in query.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (_) {}
  }
}
