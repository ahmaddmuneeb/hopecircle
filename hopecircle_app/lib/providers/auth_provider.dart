import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/user_model.dart';
import '../data/services/firebase_service.dart';

final firebaseServiceProvider = Provider<FirebaseService>((ref) => FirebaseService());

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseServiceProvider).authStateChanges;
});

final currentUserProvider = StreamProvider<UserModel?>((ref) {
  final auth = ref.watch(authStateProvider);
  final firebase = ref.watch(firebaseServiceProvider);
  return auth.when(
    data: (user) => user != null ? firebase.userStream(user.uid) : Stream.value(null),
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

class AuthNotifier extends AsyncNotifier<void> {
  FirebaseService get _firebase => ref.read(firebaseServiceProvider);

  @override
  Future<void> build() async {}

  Future<String> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String cnic,
  }) async {
    state = const AsyncLoading();
    try {
      final cred = await _firebase.signUp(email, password);
      final user = UserModel(
        id: cred.user!.uid,
        fullName: fullName,
        email: email,
        phone: phone,
        cnic: cnic,
        role: UserRole.donor,
        createdAt: DateTime.now(),
      );
      await _firebase.createUser(user);
      state = const AsyncData(null);
      return cred.user!.uid;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<UserRole> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      final cred = await _firebase.signIn(email, password);
      final user = await _firebase.getUser(cred.user!.uid);
      state = const AsyncData(null);
      return user?.role ?? UserRole.donor;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> setRole(String uid, UserRole role) async {
    await _firebase.updateUser(uid, {'role': role.name});
  }

  Future<void> logout() async {
    await _firebase.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _firebase.sendPasswordReset(email);
  }
}

final authNotifierProvider = AsyncNotifierProvider<AuthNotifier, void>(AuthNotifier.new);
