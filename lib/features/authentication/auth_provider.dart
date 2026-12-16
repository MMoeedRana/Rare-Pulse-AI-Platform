import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_user.dart';
import '../../data/repositories/repository_providers.dart';

/// Current signed-in user (null when signed out).
class AuthController extends Notifier<AppUser?> {
  @override
  AppUser? build() => null;

  /// Restores a persisted session at app start.
  Future<void> restore() async {
    try {
      state = await ref.read(authRepositoryProvider).currentUser();
    } catch (_) {
      state = null;
    }
  }

  Future<void> login(String email, String password) async {
    state = await ref.read(authRepositoryProvider).login(email, password);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String areaId,
  }) async {
    state = await ref
        .read(authRepositoryProvider)
        .register(name: name, email: email, password: password, areaId: areaId);
  }

  Future<void> sendPasswordReset(String email) =>
      ref.read(authRepositoryProvider).sendPasswordReset(email);

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? areaId,
  }) async {
    final u = state;
    if (u == null) return;
    state = await ref
        .read(authRepositoryProvider)
        .updateProfile(u.copyWith(name: name, phone: phone, areaId: areaId));
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = null;
  }
}

final authProvider = NotifierProvider<AuthController, AppUser?>(
  AuthController.new,
);
