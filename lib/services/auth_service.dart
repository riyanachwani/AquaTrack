import 'package:aquatrack/utils/auth_errors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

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
      throw const AuthFailure(
          'Couldn\'t create your account. Please try again.');
    }
  }

  /// Signs in with a Google account. Returns `null` if the user closes the
  /// account picker. A profile document is only created the first time, so
  /// signing in again never wipes a finished profile.
  Future<User?> signInWithGoogle() async {
    final googleSignIn = GoogleSignIn();
    try {
      // Start fresh so the account picker is always shown.
      await googleSignIn.signOut();
      final account = await googleSignIn.signIn();
      if (account == null) return null;

      final googleAuth = await account.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final user = (await _auth.signInWithCredential(credential)).user!;

      final ref = _userDoc(user.uid);
      final snapshot = await ref.get();
      if (!snapshot.exists) {
        await ref.set({
          'Name': user.displayName ?? '',
          'Email': user.email ?? '',
          'profileSetupComplete': false,
        });
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(AuthErrors.message(e.code));
    } catch (_) {
      throw const AuthFailure(
          'Google sign-in didn\'t finish. Please try again.');
    }
  }

  /// Whether the signed-in user has finished the profile setup steps.
  Future<bool> isProfileComplete(String uid) async {
    final doc = await _userDoc(uid).get();
    return (doc.data()?['profileSetupComplete'] as bool?) ?? false;
  }

  /// Emails a password reset link.
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      // Don't reveal whether an account exists for the address.
      if (e.code == 'user-not-found') return;
      throw AuthFailure(AuthErrors.message(e.code));
    } catch (_) {
      throw const AuthFailure(
          'Couldn\'t send the reset email. Please try again.');
    }
  }

  /// Signs out of Firebase and Google so the next sign-in starts clean.
  Future<void> signOut() async {
    try {
      await GoogleSignIn().signOut();
    } catch (_) {
      // Not signed in with Google, nothing to do.
    }
    await _auth.signOut();
  }
}
