import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:salla/models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<UserModel?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    String? phoneNumber,
  }) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      User? user = userCredential.user;
      if (user != null) {
        UserModel userModel = UserModel(
          uid: user.uid,
          email: user.email!,
          displayName: displayName,
          phoneNumber: phoneNumber ?? '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          isEmailVerified: user.emailVerified,
        );

        await _firestore
            .collection('users')
            .doc(user.uid)
            .set(userModel.toFirestore());
        return userModel;
      }
      return null;
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign in with email and password
  Future<UserModel?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;
      if (user != null) {
        DocumentSnapshot userDoc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();
        if (userDoc.exists) {
          return UserModel.fromFirestore(userDoc);
        }
      }
      return null;
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign in with Google
  Future<UserModel?> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      User? user = userCredential.user;

      if (user != null) {
        // Check if user exists in Firestore
        DocumentSnapshot userDoc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (!userDoc.exists) {
          // Create new user in Firestore
          UserModel userModel = UserModel(
            uid: user.uid,
            email: user.email!,
            displayName: user.displayName ?? 'Google User',
            phoneNumber: '',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            isEmailVerified: user.emailVerified,
          );
          await _firestore
              .collection('users')
              .doc(user.uid)
              .set(userModel.toFirestore());
          return userModel;
        } else {
          return UserModel.fromFirestore(userDoc);
        }
      }
      return null;
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign in with Facebook
  Future<UserModel?> signInWithFacebook() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login();

      if (result.status != LoginStatus.success) return null;

      final AccessToken accessToken = result.accessToken!;
      final AuthCredential credential = FacebookAuthProvider.credential(
        accessToken.token,
      );

      UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      User? user = userCredential.user;

      if (user != null) {
        // Check if user exists in Firestore
        DocumentSnapshot userDoc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();

        if (!userDoc.exists) {
          // Create new user in Firestore
          UserModel userModel = UserModel(
            uid: user.uid,
            email: user.email ?? '',
            displayName: user.displayName ?? 'Facebook User',
            phoneNumber: '',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            isEmailVerified: user.emailVerified,
          );
          await _firestore
              .collection('users')
              .doc(user.uid)
              .set(userModel.toFirestore());
          return userModel;
        } else {
          return UserModel.fromFirestore(userDoc);
        }
      }
      return null;
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Update password
  Future<void> updatePassword(String newPassword) async {
    try {
      if (currentUser != null) {
        await currentUser!.updatePassword(newPassword);
      }
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Update email
  Future<void> updateEmail(String newEmail) async {
    try {
      if (currentUser != null) {
        await currentUser!.updateEmail(newEmail);
        await _firestore.collection('users').doc(currentUser!.uid).update({
          'email': newEmail,
          'updatedAt': Timestamp.fromDate(DateTime.now()),
        });
      }
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Update profile
  Future<void> updateProfile({
    String? displayName,
    String? phoneNumber,
    String? photoUrl,
    String? address,
  }) async {
    try {
      if (currentUser != null) {
        await currentUser!.updateDisplayName(displayName);
        await currentUser!.updatePhotoURL(photoUrl);

        await _firestore.collection('users').doc(currentUser!.uid).update({
          'displayName': displayName ?? currentUser!.displayName,
          'phoneNumber': phoneNumber ?? '',
          'photoUrl': photoUrl ?? currentUser!.photoURL,
          'address': address ?? '',
          'updatedAt': Timestamp.fromDate(DateTime.now()),
        });
      }
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Get user profile
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      DocumentSnapshot userDoc = await _firestore
          .collection('users')
          .doc(uid)
          .get();
      if (userDoc.exists) {
        return UserModel.fromFirestore(userDoc);
      }
      return null;
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Update user preferences
  Future<void> updateUserPreferences(
    String uid,
    Map<String, dynamic> preferences,
  ) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'preferences': preferences,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Delete user account
  Future<void> deleteUserAccount() async {
    try {
      if (currentUser != null) {
        // Delete user data from Firestore
        await _firestore.collection('users').doc(currentUser!.uid).delete();

        // Delete user cart
        await _firestore.collection('carts').doc(currentUser!.uid).delete();

        // Delete user orders
        QuerySnapshot ordersSnapshot = await _firestore
            .collection('orders')
            .where('userId', isEqualTo: currentUser!.uid)
            .get();
        for (DocumentSnapshot doc in ordersSnapshot.docs) {
          await doc.reference.delete();
        }

        // Delete Firebase Auth user
        await currentUser!.delete();
      }
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Send email verification
  Future<void> sendEmailVerification() async {
    try {
      if (currentUser != null && !currentUser!.emailVerified) {
        await currentUser!.sendEmailVerification();
      }
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Check if email is verified
  Future<bool> isEmailVerified() async {
    try {
      if (currentUser != null) {
        await currentUser!.reload();
        return currentUser!.emailVerified;
      }
      return false;
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Handle auth exceptions
  String _handleAuthException(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
          return 'No user found with this email.';
        case 'wrong-password':
          return 'Wrong password provided.';
        case 'email-already-in-use':
          return 'An account already exists with this email.';
        case 'weak-password':
          return 'Password is too weak.';
        case 'invalid-email':
          return 'Invalid email address.';
        case 'user-disabled':
          return 'This user account has been disabled.';
        case 'too-many-requests':
          return 'Too many failed login attempts. Please try again later.';
        case 'operation-not-allowed':
          return 'This sign-in method is not enabled.';
        default:
          return e.message ?? 'An authentication error occurred.';
      }
    }
    return e.toString();
  }
}
