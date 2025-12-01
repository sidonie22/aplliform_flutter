import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// ---------------- Email + Mot de passe ----------------
  Future<String> registerEmail(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return "success";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Erreur inconnue lors de l'inscription.";
    }
  }

  Future<String> loginEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return "success";
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Erreur inconnue lors de la connexion.";
    }
  }

  /// ---------------- Google ----------------
  Future<String> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return "Connexion Google annulée.";

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);
      return "success";
    } catch (e) {
      return "Erreur Google : $e";
    }
  }

  /// ---------------- Facebook ----------------
  Future<String> signInWithFacebook(dynamic accessToken) async {
    try {
      final LoginResult result = await FacebookAuth.instance.login();
      if (result.status != LoginStatus.success) return "Connexion Facebook annulée.";

      final credential = FacebookAuthProvider.credential(accessToken.accessToken);

      await _auth.signInWithCredential(credential);
      return "success";
    } catch (e) {
      return "Erreur Facebook : $e";
    }
  }

  /// ---------------- Twitter ----------------


  /// ---------------- Apple ----------------
  Future<String> signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: credential.identityToken,
        accessToken: credential.authorizationCode,
      );

      await _auth.signInWithCredential(oauthCredential);
      return "success";
    } catch (e) {
      return "Erreur Apple : $e";
    }
  }

  /// ---------------- Déconnexion ----------------
  Future<void> signOut() async {
    await _auth.signOut();
    await GoogleSignIn().signOut();
    await FacebookAuth.instance.logOut();
    // Twitter et Apple se déconnectent automatiquement via Firebase
  }
}
