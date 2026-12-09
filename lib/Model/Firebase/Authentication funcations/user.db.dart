import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tactix_academy_manager/Controller/Api/cloudinery_class.dart';
import 'package:tactix_academy_manager/Core/SharedPrefernce/shared_pref_functions.dart';
import 'package:tactix_academy_manager/Core/important_data.dart';
import 'package:tactix_academy_manager/Model/Firebase/Team%20Database/team_database.dart';
import 'package:tactix_academy_manager/Model/Models/manager_model.dart';
import 'package:tactix_academy_manager/View/Authentications/lisence_request.dart';
import 'package:tactix_academy_manager/View/HomeScreen/home_screen.dart';

class UserDatbase {
  final _firebaseAuth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  static Color get _errorColor => Colors.red.shade700;
  static Color get _warningColor => Colors.orange.shade800;

  /// Maps [FirebaseAuthException] codes to clear, user-friendly messages.
  static String getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Incorrect email or password. Please check your credentials and try again.';
      case 'user-not-found':
        return 'No account found for this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again or use Forgot Password.';
      case 'invalid-email':
        return 'Invalid email format. Please enter a valid email address.';
      case 'missing-email':
        return 'Please enter your email address.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'email-already-in-use':
        return 'An account with this email already exists. Please sign in instead.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'operation-not-allowed':
        return 'This sign-in method is currently disabled. Please contact support.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email using a different sign-in method.';
      case 'credential-already-in-use':
        return 'This credential is already linked to another account.';
      case 'invalid-verification-code':
      case 'invalid-verification-id':
        return 'Verification failed. Please try again.';
      case 'requires-recent-login':
        return 'For security reasons, please sign in again to continue.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please wait a few minutes and try again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again.';
      case 'channel-error':
        return 'Please fill in all required fields and try again.';
      default:
        final details =
            (e.message != null && e.message!.trim().isNotEmpty) ? ' - ${e.message}' : '';
        return 'Authentication failed (${e.code})$details';
    }
  }

  /// Maps Google Sign-In [PlatformException] errors to clear messages.
  static String getPlatformErrorMessage(PlatformException e) {
    final msg = e.message ?? '';
    switch (e.code) {
      case 'sign_in_canceled':
      case 'canceled':
        return 'Google sign-in was cancelled.';
      case 'network_error':
        return 'Network error during Google sign-in. Please check your internet connection.';
      case 'sign_in_required':
        return 'Please sign in to a Google account on this device and try again.';
      case 'sign_in_failed':
        if (msg.contains('10:') || msg.contains('DEVELOPER_ERROR')) {
          return 'Google Sign-In configuration error (code 10: SHA-1/OAuth mismatch). Please contact support.';
        }
        if (msg.contains('7:') || msg.contains('NETWORK_ERROR')) {
          return 'Network error during Google sign-in. Please check your internet connection.';
        }
        if (msg.contains('12501')) {
          return 'Google sign-in was cancelled.';
        }
        if (msg.contains('12500')) {
          return 'Google Sign-In failed. Please update Google Play Services and try again.';
        }
        return msg.isNotEmpty
            ? 'Google sign-in failed: $msg'
            : 'Google sign-in failed. Please try again.';
      default:
        return msg.isNotEmpty
            ? 'Sign-in error (${e.code}): $msg'
            : 'Sign-in error (${e.code}). Please try again.';
    }
  }

  /// Maps any authentication/database/network exception to a readable message.
  static String getReadableErrorMessage(Object error, {String? fallback}) {
    if (error is FirebaseAuthException) {
      return getAuthErrorMessage(error);
    }
    if (error is PlatformException) {
      return getPlatformErrorMessage(error);
    }
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Permission denied while accessing your account data. Please contact support.';
        case 'unavailable':
        case 'deadline-exceeded':
          return 'Server is currently unreachable. Please check your internet connection and try again.';
        case 'not-found':
          return 'Account record not found.';
        default:
          return 'Database error (${error.code}): ${error.message ?? 'Please try again.'}';
      }
    }
    if (error is SocketException) {
      return 'No internet connection. Please check your network and try again.';
    }
    if (error is TimeoutException) {
      return 'Request timed out. Please check your internet connection and try again.';
    }
    return fallback ?? 'An unexpected error occurred: $error';
  }

  Future<void> signUpWithEmailPassword(BuildContext context, String name,
      String email, String password, String teamId) async {
    try {
      final cleanEmail = email.trim();
      final cleanName = name.trim();

      // Create Firebase user
      final UserCredential userCredential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        throw FirebaseAuthException(
          code: 'user-creation-failed',
          message: 'Could not create user account.',
        );
      }

      try {
        String? fcmToken;
        try {
          fcmToken = await FirebaseMessaging.instance.getToken();
        } catch (e) {
          log("Failed to get FCM token during signup: $e");
        }

        await _firestore.collection('Managers').doc(user.uid).set({
          'name': cleanName.isNotEmpty ? cleanName : 'Unknown',
          'email': cleanEmail,
          'teamId': teamId.isNotEmpty ? teamId : 'Not Assigned',
          'licenseUrl': 'Not Assigned',
          'license status': 'Not Assigned',
          'userProfile': _defaultAvatarUrl,
          'fcmToken': fcmToken ?? 'Not Assigned',
        });

        await SharedPrefFunctions().sharedPrefSignup();
        userId = user.uid;
        if (!context.mounted) return;
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (ctx) => const CoachingLicenseScreen()));
      } catch (e) {
        // Rollback user creation if Firestore fails
        try {
          await user.delete();
        } catch (deleteErr) {
          log('Failed to rollback Firebase user after Firestore error: $deleteErr');
        }
        if (!context.mounted) return;
        _handleError(context, e, 'Failed to create user profile. Please try again.');
      }
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      _handleAuthError(context, e);
    } on FirebaseException catch (e) {
      if (!context.mounted) return;
      _handleFirestoreError(context, e);
    } catch (e) {
      if (!context.mounted) return;
      _handleGenericError(context, e);
    }
  }

  Future<void> signupWithGoogle(BuildContext context) async {
    try {
      try {
        await GoogleSignIn().signOut();
      } catch (e) {
        log('GoogleSignIn signOut before sign-in ignored: $e');
      }

      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        if (!context.mounted) return;
        showSnackBar(context, 'Google sign-in was cancelled.', _warningColor);
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      if (googleAuth.idToken == null && googleAuth.accessToken == null) {
        if (!context.mounted) return;
        showSnackBar(
          context,
          'Google authentication token is missing. Please check Google Play Services and try again.',
          _errorColor,
        );
        return;
      }

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        throw FirebaseAuthException(
          code: 'google-auth-failed',
          message: 'Google authentication returned no user.',
        );
      }

      // Check existing users
      final managerDoc = await _firestore
          .collection('Managers')
          .where('email', isEqualTo: user.email)
          .get();

      if (managerDoc.docs.isNotEmpty) {
        userId = managerDoc.docs.first.id;
        await SharedPrefFunctions().sharePrefLogged();

        // Update FCM Token for existing user logging in
        try {
          String? token = await FirebaseMessaging.instance.getToken();
          if (token != null) {
            await _firestore.collection('Managers').doc(userId).update({
              'fcmToken': token,
            });
          }
        } catch (e) {
          log("Failed to update FCM token during existing Google login: $e");
        }

        if (!context.mounted) return;
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (ctx) => const HomeScreen()));
        return;
      }

      try {
        String photo = user.photoURL ?? _defaultAvatarUrl;
        try {
          final uploadedPhoto = await CloudineryClass()
              .uploadPhoto(user.photoURL ?? _defaultAvatarUrl);
          if (uploadedPhoto != null && uploadedPhoto.isNotEmpty) {
            photo = uploadedPhoto;
          }
        } catch (e) {
          log("Cloudinary upload failed during Google signup, using fallback avatar: $e");
        }

        String? fcmToken;
        try {
          fcmToken = await FirebaseMessaging.instance.getToken();
        } catch (e) {
          log("Failed to get FCM token during Google signup: $e");
        }

        await _firestore.collection('Managers').doc(user.uid).set({
          'name': user.displayName ?? 'Google User',
          'email': user.email,
          'userProfile': photo,
          'teamId': 'Not Assigned',
          'licenseUrl': 'Not Assigned',
          'license status': 'Not Assigned',
          'fcmToken': fcmToken ?? 'Not Assigned',
        });

        await SharedPrefFunctions().sharedPrefSignup();
        userId = user.uid;
        if (!context.mounted) return;
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (ctx) => const CoachingLicenseScreen()));
      } catch (e) {
        try {
          await _firebaseAuth.signOut();
          await GoogleSignIn().signOut();
        } catch (_) {}
        if (!context.mounted) return;
        _handleError(context, e, 'Failed to complete Google sign-in.');
      }
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      _handleAuthError(context, e);
    } on PlatformException catch (e) {
      if (!context.mounted) return;
      final isCancelled = e.code == 'sign_in_canceled' ||
          e.code == 'canceled' ||
          (e.message?.contains('12501') ?? false);
      showSnackBar(
        context,
        getPlatformErrorMessage(e),
        isCancelled ? _warningColor : _errorColor,
      );
    } on FirebaseException catch (e) {
      if (!context.mounted) return;
      _handleFirestoreError(context, e);
    } catch (e) {
      if (!context.mounted) return;
      _handleGenericError(context, e);
    }
  }

  Future<void> signInWithEmailPassword(
      BuildContext context,
      TextEditingController emailController,
      TextEditingController passwordController,
      TextEditingController nameController) async {
    try {
      final email = emailController.text.trim();
      final password = passwordController.text.trim();
      final name = nameController.text.trim();

      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final snapshot = await _firestore
          .collection('Managers')
          .where('email', isEqualTo: email)
          .get();

      if (snapshot.docs.isEmpty) {
        await _firebaseAuth.signOut();
        if (!context.mounted) return;
        showSnackBar(
          context,
          'Account profile not found. Please sign up first or contact support.',
          _errorColor,
        );
        return;
      }

      final userDoc = snapshot.docs.first;
      final userData = userDoc.data();
      final storedName = (userData['name'] ?? '').toString().trim();

      if (storedName.toLowerCase() != name.toLowerCase()) {
        await _firebaseAuth.signOut();
        if (!context.mounted) return;
        showSnackBar(
          context,
          'Incorrect name for this account. Please enter your registered name.',
          _errorColor,
        );
        return;
      }

      userId = userDoc.id;

      // Update FCM Token during email sign in
      try {
        String? token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          await _firestore.collection('Managers').doc(userId).update({
            'fcmToken': token,
          });
        }
      } catch (e) {
        log("Failed to update FCM token during login: $e");
      }

      await SharedPrefFunctions().sharePrefTeamCreated();
      if (!context.mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      _handleAuthError(context, e);
    } on FirebaseException catch (e) {
      if (!context.mounted) return;
      _handleFirestoreError(context, e);
    } catch (e) {
      if (!context.mounted) return;
      _handleGenericError(context, e);
    }
  }

  Future<void> uploadLicense(String imagePath) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await _firestore
          .collection('Managers')
          .doc(user.uid)
          .update({'licenseUrl': imagePath, 'license status': 'pending'});
    } on FirebaseException catch (e) {
      log('License upload failed: ${e.message}');
      rethrow;
    }
  }

  Future<void> uploadTeamId(String teamId) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      await _firestore.collection('Managers').doc(user.uid).update({
        'teamId': teamId,
      });
    } on FirebaseException catch (e) {
      log('Team ID update failed: ${e.message}');
      rethrow;
    }
  }

  Future<User?> reloadAndFetchUser() async {
    try {
      await _firebaseAuth.currentUser?.reload();
      return _firebaseAuth.currentUser;
    } on FirebaseAuthException catch (e) {
      log('User reload failed: ${e.message}');
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchUserData() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return null;

      final userDoc =
          await _firestore.collection('Managers').doc(user.uid).get();
      return userDoc.data();
    } on FirebaseException catch (e) {
      log('User data fetch failed: ${e.message}');
      return null;
    }
  }

  // Error handling helpers
  void _handleAuthError(BuildContext context, FirebaseAuthException e) {
    log('FirebaseAuth error [${e.code}]: ${e.message}');
    showSnackBar(context, getAuthErrorMessage(e), _errorColor);
  }

  void _handleFirestoreError(BuildContext context, FirebaseException e) {
    log('Firestore error [${e.code}]: ${e.message}');
    showSnackBar(
      context,
      getReadableErrorMessage(e),
      _errorColor,
    );
  }

  void _handleGenericError(BuildContext context, Object e) {
    log('Unexpected auth error: $e');
    showSnackBar(
      context,
      getReadableErrorMessage(e),
      _errorColor,
    );
  }

  void _handleError(BuildContext context, Object e, String fallbackMessage) {
    log('Auth flow error: $e');
    showSnackBar(
      context,
      getReadableErrorMessage(e, fallback: fallbackMessage),
      _errorColor,
    );
  }

  // Universal snackbar display
  void showSnackBar(BuildContext context, String message, Color color) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<ManagerModel?> getUser() async {
    final teamId = await TeamDatabase().getTeamId();
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (teamId.isNotEmpty && userId != null) {
      final snapShot = await FirebaseFirestore.instance
          .collection('Managers')
          .doc(userId)
          .get();
      if (snapShot.exists) {
        final data = snapShot.data();
        if (data != null) {
          return ManagerModel.fromFirestore(data, userId);
        }
      }
    }
    return null; // Return null if no data is found
  }

  Future<void> deleteAccount() async {
    final teamId = await TeamDatabase().getTeamId();
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (teamId.isNotEmpty && userId != null) {
      // Delete the team document
      await FirebaseFirestore.instance.collection('Teams').doc(teamId).delete();

      // Delete the manager document
      await FirebaseFirestore.instance
          .collection('Managers')
          .doc(userId)
          .delete();

      // Fetch and delete all player documents associated with the teamId
      final playersSnapshot = await FirebaseFirestore.instance
          .collection('Players')
          .where('teamId', isEqualTo: teamId)
          .get();

      for (var doc in playersSnapshot.docs) {
        await doc.reference.delete();
      }
    }
  }

  Future<void> updateUserName(String newName) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      await FirebaseFirestore.instance
          .collection('Managers')
          .doc(userId)
          .update({'name': newName});
    }
  }

  Future<void> uplaodUserProfile(String newImage) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      await FirebaseFirestore.instance
          .collection('Managers')
          .doc(userId)
          .update({'userProfile': newImage});
    }
  }

  Future<void> updateFcmToken() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        String? token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          await _firestore.collection('Managers').doc(user.uid).update({
            'fcmToken': token,
          });
          log("FCM Token updated successfully: $token");
        }
      }
    } catch (e) {
      log("Failed to update FCM token: $e");
    }
  }

  static const _defaultAvatarUrl =
      'https://res.cloudinary.com/dplpu9uc5/image/upload/v1734508378/Default_avatar_uznlbr.jpg';
}
