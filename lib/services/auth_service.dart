import 'package:aquatrack/utils/auth_errors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Thrown by [AuthService] with a message that is safe to show on screen.
class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}

/// All sign-in, sign-up and account calls in one place, so the screens only
/// deal with results and readable errors.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _authOverride = auth,
        _firestoreOverride = firestore;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  /// Signs in an existing account. Unlike the old login flow, this never
  /// creates a new account or touches the user's saved profile.
  Future<User> signIn({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(AuthErrors.message(e.code));
    } catch (_) {
      throw const AuthFailure('Couldn\'t sign in. Please try again.');
    }
  }

  /// Creates a new account and its profile document.
  Future<User> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user!;
      await user.updateDisplayName(name.trim());
      await _userDoc(user.uid).set({
        'Name': name.trim(),
        'Email': email.trim(),
        'profileSetupComplete': false,
      });
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(AuthErrors.message(e.code));
    } on FirebaseException {
      throw const AuthFailure(
          'Your account was created, but saving your profile failed. Please log in again.');
    } catch (_) {
      throw const AuthFailure('Couldn\'t create your account. Please try again.');
    }
  }

  /// Whether the signed-in user has finished the profile setup steps.
  Future<bool> isProfileComplete(String uid) async {
    final doc = await _userDoc(uid).get();
    return (doc.data()?['profileSetupComplete'] as bool?) ?? false;
  }
}
