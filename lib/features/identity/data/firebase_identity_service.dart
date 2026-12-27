import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/google_client_config.dart';

final identityServiceProvider = Provider<FirebaseIdentityService>(
  (ref) => FirebaseIdentityService(),
);

class FirebaseIdentityService {
  FirebaseAuth get auth => FirebaseAuth.instance;
  static Future<void>? googleInitialization;
  Future<void> signIn(String email, String password) => _run(() async {
    await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  });
  Future<void> register(String email, String password) => _run(() async {
    final result = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await result.user?.sendEmailVerification();
  });
  Future<void> google() => _run(() async {
    if (kIsWeb) {
      await auth.signInWithPopup(GoogleAuthProvider());
      return;
    }
    googleInitialization ??= GoogleSignIn.instance.initialize(
      serverClientId: GoogleClientConfig.webClientId,
    );
    try {
      await googleInitialization;
    } catch (_) {
      googleInitialization = null;
      rethrow;
    }
    final googleUser = await GoogleSignIn.instance.authenticate();
    final token = googleUser.authentication.idToken;
    if (token == null) {
      throw const AppException(
        'Google did not return an identity token. Try again.',
      );
    }
    await auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: token),
    );
  });
  Future<void> resetEmail(String email) =>
      _run(() => auth.sendPasswordResetEmail(email: email.trim()));
  Future<void> changePassword(String current, String next) => _run(() async {
    final user = auth.currentUser;
    if (user?.email == null) {
      throw const AppException('Sign in again before changing your password.');
    }
    await user!.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: current),
    );
    await user.updatePassword(next);
  });
  Future<void> sendVerification() => _run(() async {
    await auth.currentUser?.sendEmailVerification();
  });
  Future<void> signOut() => _run(() async {
    await auth.signOut();
    if (!kIsWeb && googleInitialization != null) {
      await GoogleSignIn.instance.signOut();
    }
  });
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AppException(switch (e.code) {
        'invalid-email' => 'Enter a valid email address.',
        'email-already-in-use' =>
          'An account already uses this email. Sign in instead.',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'Email or password is incorrect.',
        'weak-password' =>
          'Choose a stronger password with at least 8 characters.',
        'too-many-requests' => 'Too many attempts. Please try again later.',
        'network-request-failed' => 'Check your connection and try again.',
        'requires-recent-login' => 'Sign in again to continue.',
        'operation-not-allowed' =>
          'This sign-in method has not been enabled for the app.',
        _ => 'Sign-in could not be completed. Try again.',
      });
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AppException('Google sign-in cancelled.');
      }
      throw const AppException(
        'Google sign-in could not start. Check the Android app configuration.',
      );
    }
  }
}
