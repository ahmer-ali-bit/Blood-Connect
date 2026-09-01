import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthServices {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ===========================================================================
  // SIGN UP
  // ===========================================================================
  static Future<UserCredential> signUp({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? bloodGroup,
    String? location,
  }) async {
    try {
      final UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password.trim(),
          );

      final String uid = userCredential.user!.uid;

      await userCredential.user!.updateDisplayName(name.trim());

      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone?.trim() ?? '',
        'bloodGroup': bloodGroup ?? 'O+',
        'location': location?.trim() ?? '',
        'age': '18',
        'gender': 'Not specified',
        'lastDonation': 'Never',
        'totalDonations': '0 Times',
        'donorSince': DateTime.now().year.toString(),
        'image': '',
        'isAvailableAsDonor': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      // PlatformException / generic (ERROR_EMAIL_ALREADY_IN_USE etc.)
      throw _handleAuthException(e);
    }
  }

  // ===========================================================================
  // LOGIN
  // ===========================================================================
  static Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ===========================================================================
  // FORGOT PASSWORD
  // ===========================================================================
  static Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ===========================================================================
  // GET USER DATA
  // ===========================================================================
  static Future<Map<String, dynamic>?> getUserData([String? uid]) async {
    try {
      final String userUid = uid ?? _auth.currentUser?.uid ?? '';
      if (userUid.isEmpty) return null;

      final DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userUid)
          .get();

      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching user data: $e');
      return null;
    }
  }

  // ===========================================================================
  // GOOGLE SIGN-IN
  // ===========================================================================
  static Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();

      // 1. Google popup trigger
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        return null; // User ne cancel kar diya
      }

      // 2. Tokens obtain karein
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // 3. OAuth Credential create karein
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 4. Firebase Sign-In
      UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final User? user = userCredential.user;

      if (user != null) {
        // 5. Firestore Document Check & Create
        final docRef = _firestore.collection('users').doc(user.uid);
        final docSnapshot = await docRef.get();

        if (!docSnapshot.exists) {
          await docRef.set({
            'uid': user.uid,
            'name': user.displayName ?? 'Blood Donor',
            'email': user.email ?? '',
            'phone': user.phoneNumber ?? '',
            'bloodGroup': 'O+',
            'location': '',
            'age': '18',
            'gender': 'Not specified',
            'lastDonation': 'Never',
            'totalDonations': '0 Times',
            'donorSince': DateTime.now().year.toString(),
            'image': user.photoURL ?? '',
            'isAvailableAsDonor': true,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      debugPrint("Google Sign-In Error: $e");
      throw 'Google Sign-In failed. Please check SHA-1 in Firebase Console.';
    }
  }

  // ===========================================================================
  // LOGOUT
  // ===========================================================================
  static Future<void> logout() async {
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    await _auth.signOut();
  }

  // ===========================================================================
  // 🟢 ERROR HANDLER → clean message for SnackBar
  // ===========================================================================
  static String _handleAuthException(dynamic e) {
    // FirebaseAuthException
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'email-already-in-use':
        case 'ERROR_EMAIL_ALREADY_IN_USE':
          return 'An account already exists with this email address.';
        case 'user-not-found':
        case 'ERROR_USER_NOT_FOUND':
          return 'No user found with this email.';
        case 'wrong-password':
        case 'ERROR_WRONG_PASSWORD':
        case 'invalid-credential':
          return 'Incorrect email or password. Please try again.';
        case 'invalid-email':
        case 'ERROR_INVALID_EMAIL':
          return 'Please enter a valid email address.';
        case 'weak-password':
        case 'ERROR_WEAK_PASSWORD':
          return 'Password is too weak. Use at least 6 characters.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        case 'network-request-failed':
          return 'No internet connection. Check your network.';
        case 'operation-not-allowed':
          return 'This sign-in method is not enabled.';
        default:
          return e.message ?? 'Authentication failed. Please try again.';
      }
    }

    // PlatformException / string errors
    final String msg = e.toString().toLowerCase();

    if (msg.contains('email_already_in_use') ||
        msg.contains('email-already-in-use') ||
        msg.contains('already in use')) {
      return 'An account already exists with this email address.';
    }
    if (msg.contains('wrong-password') || msg.contains('invalid-credential')) {
      return 'Incorrect email or password. Please try again.';
    }
    if (msg.contains('user-not-found')) {
      return 'No user found with this email.';
    }
    if (msg.contains('network')) {
      return 'No internet connection. Check your network.';
    }
    if (msg.contains('weak-password')) {
      return 'Password is too weak. Use at least 6 characters.';
    }

    // Clean "Exception: " / "PlatformException(...)" noise
    String clean = e.toString();
    clean = clean.replaceAll(RegExp(r'^Exception:\s*'), '');
    clean = clean.replaceAll(RegExp(r'^PlatformException\([^)]*\)\s*'), '');

    if (clean.length > 120) {
      return 'Something went wrong. Please try again.';
    }
    return clean.isEmpty ? 'Authentication failed. Please try again.' : clean;
  }
}
