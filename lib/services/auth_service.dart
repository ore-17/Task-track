import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Stream: tells app if user logged in or out
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // ---- Auth Methods ----

  // Sign In
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      // Preserve the error code for better error handling
      throw Exception('${e.code}: ${e.message ?? e.toString()}');
    } catch (e) {
      // Handle any other errors
      throw Exception(e.toString());
    }
  }

  // Register
  Future<User?> createUser({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      // Preserve the error code for better error handling
      throw Exception('${e.code}: ${e.message ?? e.toString()}');
    } catch (e) {
      // Handle any other errors
      throw Exception(e.toString());
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  // Current user ID
  String? get currentUserId => _firebaseAuth.currentUser?.uid;
}
