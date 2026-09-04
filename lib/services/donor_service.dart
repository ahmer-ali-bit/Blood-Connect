import 'package:blood_connect/services/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class DonorService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ✅ Collection name defined
  static const String collection = 'blood_requests';

  // ─────────────────────────────────────────────
  // ✅ MARK BLOOD REQUEST AS DONATED
  // ─────────────────────────────────────────────
  static Future<void> markAsDonated(String requestId) async {
    final user = _auth.currentUser;
    if (user == null) throw 'Please login first.';

    final docRef = _firestore.collection(collection).doc(requestId);
    final snap = await docRef.get();

    if (!snap.exists) throw 'Blood request not found.';

    final data = snap.data()!;

    await docRef.update({
      'status': 'donated',
      'donatedAt': FieldValue.serverTimestamp(),
      'donatedBy': user.uid,
    });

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
  // 🔓 STREAM DONORS BY STATUS (Admin/Volunteer)
  // ─────────────────────────────────────────────
  static Stream<List<Map<String, String>>> streamDonorsByStatus(
    String status,
  ) async* {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      yield [];
      return;
    }

    final currentUid = currentUser.uid;

    try {
      await for (final requestsSnap
          in _firestore
              .collection(collection)
              .where('status', isEqualTo: status)
              .snapshots()) {
        if (_auth.currentUser == null) {
          yield [];
          break;
        }

        if (status == 'pending') {
          yield* _buildPendingDonorsList(requestsSnap, currentUid);
        } else {
          yield* _buildDonatedDonorsList(requestsSnap, currentUid);
        }
      }
    } catch (e) {
      debugPrint('streamDonorsByStatus error: $e');
      yield [];
    }
  }

  // PENDING: Latest 1 per user
  static Stream<List<Map<String, String>>> _buildPendingDonorsList(
    QuerySnapshot<Map<String, dynamic>> requestsSnap,
    String currentUid,
  ) async* {
    final Map<String, Map<String, dynamic>> latestRequestsByUser = {};
    final Map<String, String> requestDocIds = {};

    for (final reqDoc in requestsSnap.docs) {
      final reqData = reqDoc.data();
      final reqUserId = reqData['requesterId']?.toString() ?? '';
      if (reqUserId.isEmpty || reqUserId == currentUid) continue;

      final existing = latestRequestsByUser[reqUserId];
      if (existing == null) {
        latestRequestsByUser[reqUserId] = reqData;
        requestDocIds[reqUserId] = reqDoc.id;
      } else {
        final existingTime = existing['createdAt'];
        final newTime = reqData['createdAt'];
        if (existingTime is Timestamp && newTime is Timestamp) {
          if (newTime.compareTo(existingTime) > 0) {
            latestRequestsByUser[reqUserId] = reqData;
            requestDocIds[reqUserId] = reqDoc.id;
          }
        }
      }
    }

    final list = <Map<String, String>>[];
    for (final entry in latestRequestsByUser.entries) {
      final userId = entry.key;
      final reqData = entry.value;

      try {
        final userDoc = await _firestore.collection('users').doc(userId).get();
        if (!userDoc.exists) continue;

        final userData = userDoc.data()!;

        list.add({
          'id': userId,
          'name': userData['name']?.toString() ?? 'Donor',
          'image': userData['image']?.toString() ?? '',
          'phone': userData['phone']?.toString() ?? '',
          'hasActiveRequest': 'true',
          'requestId': requestDocIds[userId] ?? '',
          'requestBloodGroup': reqData['bloodGroup']?.toString() ?? '',
          'requestLocation': reqData['location']?.toString() ?? '',
          'requestUnits': reqData['units']?.toString() ?? '',
          'requestContactPhone': reqData['requesterPhone']?.toString() ?? '',
          'requestWhatsappPhone': reqData['whatsappPhone']?.toString() ?? '',
          'requestStatus': 'pending',
        });
      } catch (e) {
        debugPrint('User fetch skip for $userId: $e');
      }
    }

    yield list;
  }

  // DONATED: ALL requests
  static Stream<List<Map<String, String>>> _buildDonatedDonorsList(
    QuerySnapshot<Map<String, dynamic>> requestsSnap,
    String currentUid,
  ) async* {
    final list = <Map<String, String>>[];

    for (final reqDoc in requestsSnap.docs) {
      final reqData = reqDoc.data();
      final reqUserId = reqData['requesterId']?.toString() ?? '';
      if (reqUserId.isEmpty || reqUserId == currentUid) continue;

      try {
        final userDoc = await _firestore
            .collection('users')
            .doc(reqUserId)
            .get();
        if (!userDoc.exists) continue;

        final userData = userDoc.data()!;

        list.add({
          'id': reqUserId,
          'name': userData['name']?.toString() ?? 'Donor',
          'image': userData['image']?.toString() ?? '',
          'phone': userData['phone']?.toString() ?? '',
          'hasActiveRequest': 'false',
          'requestId': reqDoc.id,
          'requestBloodGroup': reqData['bloodGroup']?.toString() ?? '',
          'requestLocation': reqData['location']?.toString() ?? '',
          'requestUnits': reqData['units']?.toString() ?? '',
          'requestContactPhone': reqData['requesterPhone']?.toString() ?? '',
          'requestWhatsappPhone': reqData['whatsappPhone']?.toString() ?? '',
          'requestStatus': 'donated',
        });
      } catch (e) {
        debugPrint('User fetch skip for $reqUserId: $e');
      }
    }

    yield list;
  }

  // ─────────────────────────────────────────────
  // 🔒 DONOR SUMMARY (Normal Users - Lifetime Count)
  // ─────────────────────────────────────────────
  static Stream<List<Map<String, dynamic>>> streamDonorSummary() async* {
    if (_auth.currentUser == null) {
      yield [];
      return;
    }

    try {
      await for (final requestsSnap
          in _firestore.collection(collection).snapshots()) {
        if (_auth.currentUser == null) {
          yield [];
          break;
        }

        final Map<String, int> groupCount = {
          'A+': 0,
          'A-': 0,
          'B+': 0,
          'B-': 0,
          'AB+': 0,
          'AB-': 0,
          'O+': 0,
          'O-': 0,
        };

        int totalAvailable = 0;
        final Set<String> countedUsers = {};

        for (final doc in requestsSnap.docs) {
          final data = doc.data();
          final userId = data['requesterId']?.toString() ?? '';
          if (userId.isEmpty) continue;

          if (countedUsers.contains(userId)) continue;
          countedUsers.add(userId);

          final String bg = data['bloodGroup']?.toString().trim() ?? '';
          if (groupCount.containsKey(bg)) {
            groupCount[bg] = groupCount[bg]! + 1;
            totalAvailable++;
          }
        }

        final summary = <Map<String, dynamic>>[];
        summary.add({
          'bloodGroup': 'All',
          'count': totalAvailable,
          'isTotal': true,
        });

        groupCount.forEach((group, count) {
          if (count > 0) {
            summary.add({
              'bloodGroup': group,
              'count': count,
              'isTotal': false,
            });
          }
        });

        yield summary;
      }
    } catch (e) {
      debugPrint('streamDonorSummary error: $e');
      yield [];
    }
  }
}
