import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

abstract class AuthService {
  Future<UserCredential> anonymousUserSignIn();
  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  @override
  Future<void> signOut() async {
    debugPrint("Entered sign out");
    await FirebaseAuth.instance.signOut();
    debugPrint("Signed OUT !!!");
  }

  @override
  Future<UserCredential> anonymousUserSignIn() async {
    try {
      final UserCredential userCredential = await FirebaseAuth.instance
          .signInAnonymously();
      debugPrint(
        '''\nUID: ${userCredential.user?.uid}\nisAnonymous: ${userCredential.user?.isAnonymous}\nproviderData: ${userCredential.user?.providerData}''',
      );
      return userCredential;
    } on FirebaseAuthException {
      rethrow;
    }
  }
}
