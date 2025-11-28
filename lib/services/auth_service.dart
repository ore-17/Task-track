import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart'; 

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Add a constructor to explicitly set persistence for web
  AuthService() {
    if (kIsWeb) {
      _firebaseAuth.setPersistence(Persistence.LOCAL);
    }
  }

  // Stream: tells app if user logged in or out
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // ---- Auth Methods ----

  // Sign In
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    // Debug log: method entry (do not log password)
    print('[AuthService] signIn called email=$email');
    try {
      UserCredential result = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Debug log: success
      print('[AuthService] signIn success uid=${result.user?.uid}');
      return result.user;
    } on FirebaseAuthException catch (e) {
      // Debug log: error
      print('[AuthService] signIn error code=${e.code} message=${e.message}');
      // Preserve the error code for better error handling
      throw Exception('${e.code}: ${e.message ?? e.toString()}');
    } catch (e) {
      // Debug log: generic error
      print('[AuthService] signIn error $e');
      // Handle any other errors
      throw Exception(e.toString());
    }
  }

  // Register
  Future<User?> createUser({
    required String email,
    required String password,
  }) async {
    // Debug log: method entry (do not log password)
    print('[AuthService] createUser called email=$email');
    try {
      UserCredential result = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Debug log: success
      print('[AuthService] createUser success uid=${result.user?.uid}');
      return result.user;
    } on FirebaseAuthException catch (e) {
      // Debug log: error
      print('[AuthService] createUser error code=${e.code} message=${e.message}');
      // Preserve the error code for better error handling
      throw Exception('${e.code}: ${e.message ?? e.toString()}');
    } catch (e) {
      // Debug log: generic error
      print('[AuthService] createUser error $e');
      // Handle any other errors
      throw Exception(e.toString());
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  // Send Password Reset Email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException {
      rethrow; // Rethrow the specific Firebase exception for the UI to handle.
    } catch (e) {
      // Catch any other unexpected errors.
      throw Exception('An unexpected error occurred while sending the password reset email.');
    }
  }

  // Current user
  User? get currentUser => _firebaseAuth.currentUser;

  // Current user ID
  String? get currentUserId => _firebaseAuth.currentUser?.uid;
}
