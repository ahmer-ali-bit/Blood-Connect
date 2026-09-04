import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthServices {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ─────────────────────────────────────────────
  // 🔑 ROLE MANAGEMENT
  // ─────────────────────────────────────────────
  static Future<String> getCurrentUserRole() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return 'user';

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return doc.data()?['role']?.toString() ?? 'user';
      }
      return 'user';
    } catch (e) {
      debugPrint('getCurrentUserRole error: $e');
      return 'user';
    }
  }

  static bool isAdminOrVolunteer(String role) {
    return role == 'admin' || role == 'volunteer';
  }

  // ─────────────────────────────────────────────
  // ✉️ EMAIL VERIFICATION HELPERS
  // ─────────────────────────────────────────────

  static Future<void> sendVerificationEmail() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw 'No user logged in.';
      if (user.emailVerified) return;

      await user.sendEmailVerification();
      debugPrint('Verification email sent to ${user.email}');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'too-many-requests') {
        throw 'Too many requests. Please wait before trying again.';
      }
      throw 'Failed to send verification email. Please try again.';
    } catch (e) {
      throw 'Failed to send verification email.';
    }
  }

  static Future<bool> checkEmailVerified() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      await user.reload();
      final freshUser = _auth.currentUser;
      return freshUser?.emailVerified ?? false;
    } catch (e) {
      debugPrint('checkEmailVerified error: $e');
      return false;
    }
  }

  static String? getCurrentUserEmail() {
    return _auth.currentUser?.email;
  }

  // ─────────────────────────────────────────────
  // 📝 STEP 1: CREATE AUTH USER ONLY (No Firestore Yet)
  // Sirf Firebase Auth account create karega, Firestore mein data
  // baad mein tab save hoga jab email verify ho jaye.
  // ─────────────────────────────────────────────
  static Future<UserCredential> createAuthUserOnly({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password.trim(),
          );

      await userCredential.user!.updateDisplayName(name.trim());
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ─────────────────────────────────────────────
  // 📝 STEP 2: SAVE FULL PROFILE TO FIRESTORE
  // Yeh sirf tab call hoga jab email verified ho.
  // ─────────────────────────────────────────────
  static Future<void> saveUserProfileToFirestore({
    required String name,
    required String email,
    String? phone,
    String? bloodGroup,
    String? location,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw 'No user session found.';

      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone?.trim() ?? '',
        'bloodGroup': bloodGroup ?? 'O+',
        'location': location?.trim() ?? '',
        'role': 'user',
        'age': '18',
        'gender': 'Not specified',
        'lastDonation': 'Never',
        'totalDonations': '0 Times',
        'donorSince': DateTime.now().year.toString(),
        'image': '',
        'isAvailableAsDonor': true,
        'emailVerified': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      debugPrint('User profile saved to Firestore successfully');
    } catch (e) {
      debugPrint('saveUserProfileToFirestore error: $e');
      throw 'Failed to save profile. Please try again.';
    }
  }

  // ─────────────────────────────────────────────
  // 🗑️ DELETE UNVERIFIED USER (Cleanup)
  // Agar user verify na kare aur Sign Up par wapis jaye
  // to Firebase Auth se account delete karke clean karna.
  // ─────────────────────────────────────────────
  static Future<void> deleteUnverifiedUser() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      if (!user.emailVerified) {
        await user.delete();
        debugPrint('Unverified user deleted from Firebase Auth');
      }
    } catch (e) {
      debugPrint('deleteUnverifiedUser error: $e');
    }
  }

  // ─────────────────────────────────────────────
  // 🔑 LOGIN
  // ─────────────────────────────────────────────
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

  // ─────────────────────────────────────────────
  // 📧 PASSWORD RESET
  // ─────────────────────────────────────────────
  static Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // ─────────────────────────────────────────────
  // 👤 FETCH USER DATA
  // ─────────────────────────────────────────────
  static Future<Map<String, dynamic>?> getUserData([String? uid]) async {
    try {
      final String userUid = uid ?? _auth.currentUser?.uid ?? '';
      if (userUid.isEmpty) return null;

      final doc = await _firestore.collection('users').doc(userUid).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching user data: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────────
  // 🌐 GOOGLE SIGN IN (Direct save because Google emails are pre-verified)
  // ─────────────────────────────────────────────
  static Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final User? user = userCredential.user;

      if (user != null) {
        final docRef = _firestore.collection('users').doc(user.uid);
        final docSnapshot = await docRef.get();

        if (!docSnapshot.exists) {
          // Google user hai to already verified hai — direct save
          await docRef.set({
            'uid': user.uid,
            'name': user.displayName ?? 'Blood Donor',
            'email': user.email ?? '',
            'phone': user.phoneNumber ?? '',
            'bloodGroup': 'O+',
            'location': '',
            'role': 'user',
            'age': '18',
            'gender': 'Not specified',
            'lastDonation': 'Never',
            'totalDonations': '0 Times',
            'donorSince': DateTime.now().year.toString(),
            'image': user.photoURL ?? '',
            'isAvailableAsDonor': true,
            'emailVerified': true,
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

  // ─────────────────────────────────────────────
  // 🚪 LOGOUT
  // ─────────────────────────────────────────────
  static Future<void> logout() async {
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    await _auth.signOut();
  }

  // ─────────────────────────────────────────────
  // ⚠️ ERROR HANDLING
  // ─────────────────────────────────────────────
  static String _handleAuthException(dynamic e) {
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

    String clean = e.toString();
    clean = clean.replaceAll(RegExp(r'^Exception:\s*'), '');
    clean = clean.replaceAll(RegExp(r'^PlatformException\([^)]*\)\s*'), '');

    if (clean.length > 120) {
      return 'Something went wrong. Please try again.';
    }
    return clean.isEmpty ? 'Authentication failed. Please try again.' : clean;
  }
}
