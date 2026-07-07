import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/entities.dart';
import '../firestore/firestore_service.dart';

class AuthResult {
  const AuthResult.user(this.user) : isAdmin = false;
  const AuthResult.admin() : isAdmin = true, user = null;

  final bool isAdmin;
  final User? user;
}

class AuthService {
  AuthService({FirebaseAuth? auth, FirestoreService? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirestoreService();

  static const adminEmail = 'abdulrehman@gmail.com';
  static const adminPassword = 'admin123456';
  static const _rememberEmailKey = 'remember_email';
  static const _rememberAdminKey = 'remember_admin';

  final FirebaseAuth _auth;
  final FirestoreService _firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<AuthResult> signIn({
    required String email,
    required String password,
    required bool remember,
  }) async {
    await _ensurePersistence();

    final normalizedEmail = email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_rememberEmailKey, remember ? normalizedEmail : '');

    if (normalizedEmail == adminEmail && password == adminPassword) {
      await prefs.setBool(_rememberAdminKey, remember);
      return const AuthResult.admin();
    }

    await prefs.setBool(_rememberAdminKey, false);
    final credential = await _auth.signInWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
    return AuthResult.user(credential.user);
  }

  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String address = '',
  }) async {
    await _ensurePersistence();

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
    final user = credential.user;
    if (user != null) {
      await user.updateDisplayName(name.trim());
      await _firestore.createUserProfile(
        AppUser(
          id: user.uid,
          name: name.trim(),
          email: user.email ?? email.trim().toLowerCase(),
          phone: phone.trim(),
          address: address.trim(),
          createdAt: DateTime.now(),
        ),
      );
    }
    return credential;
  }

  Future<void> sendPasswordReset(String email) async {
    await _ensurePersistence();
    return _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberAdminKey, false);
    await _auth.signOut();
  }

  Future<String> rememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_rememberEmailKey) ?? '';
  }

  Future<void> _ensurePersistence() async {
    try {
      await _auth.setPersistence(Persistence.LOCAL);
    } on FirebaseAuthException {
      // Ignore persistence-related errors and continue with the default auth behavior.
    }
  }

  Future<bool> isRememberedAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_rememberAdminKey) ?? false;
  }
}
