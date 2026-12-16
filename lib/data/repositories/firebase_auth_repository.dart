import 'package:firebase_auth/firebase_auth.dart';

import '../../core/errors/app_exception.dart';
import '../local/local_db.dart';
import '../models/app_user.dart';
import 'repositories.dart';

/// Real authentication through Firebase Auth. Used only when Firebase is
/// configured. Profile extras (area, phone) are kept locally per account.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._db, {FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final LocalDb _db;
  final FirebaseAuth _auth;

  @override
  bool get isDemo => false;

  String _key(User u) => 'fb:${u.uid}';

  AppUser _profile(User u, {String? name, String? areaId}) {
    final stored = _db.users.get(_key(u));
    if (stored is Map) {
      try {
        return AppUser.fromMap(stored);
      } catch (_) {}
    }
    final user = AppUser(
      id: u.uid,
      name: name ?? u.displayName ?? (u.email ?? 'User').split('@').first,
      email: u.email ?? '',
      areaId: areaId ?? 'johar-town',
      createdAt: u.metadata.creationTime ?? DateTime.now(),
      isDemo: false,
    );
    _db.users.put(_key(u), user.toMap());
    return user;
  }

  AppException _map(FirebaseAuthException e) => AppException(switch (e.code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Incorrect email or password.',
    'email-already-in-use' => 'An account with this email already exists.',
    'weak-password' => 'Please choose a stronger password.',
    'invalid-email' => 'Enter a valid email address.',
    'network-request-failed' => 'No internet connection. Please try again.',
    'too-many-requests' => 'Too many attempts. Please try again later.',
    _ => 'Authentication failed. Please try again.',
  });

  @override
  Future<AppUser?> currentUser() async {
    final u = _auth.currentUser;
    return u == null ? null : _profile(u);
  }

  @override
  Future<AppUser> login(String email, String password) async {
    try {
      final c = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _profile(c.user!);
    } on FirebaseAuthException catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String areaId,
  }) async {
    try {
      final c = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await c.user!.updateDisplayName(name.trim());
      return _profile(c.user!, name: name.trim(), areaId: areaId);
    } on FirebaseAuthException catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _map(e);
    }
  }

  @override
  Future<AppUser> updateProfile(AppUser user) async {
    final u = _auth.currentUser;
    if (u != null) {
      await _db.users.put(_key(u), user.toMap());
      if (u.displayName != user.name) await u.updateDisplayName(user.name);
    }
    return user;
  }

  @override
  Future<void> logout() => _auth.signOut();
}
