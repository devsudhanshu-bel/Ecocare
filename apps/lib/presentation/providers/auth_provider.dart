import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../data/providers/repository_providers.dart';
import '../blocs/auth/auth_state.dart';

part 'auth_provider.g.dart';

@riverpod
class Auth extends _$Auth {
  @override
  FutureOr<AuthState> build() async {
    final repository = ref.read(authRepositoryProvider);
    final user = await repository.getCurrentUser();

    if (user != null) {
      return Authenticated(user);
    }
    return Unauthenticated();
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user =
          await ref.read(authRepositoryProvider).login(email, password);
      return Authenticated(user);
    });
  }

  Future<void> signup(String name, String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref
          .read(authRepositoryProvider)
          .register(name, email, password);
      return Authenticated(user);
    });
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    await ref.read(authRepositoryProvider).logout();
    state = AsyncData(Unauthenticated());
  }

  Future<void> updateProfile(
      {String? name, String? email, XFile? image}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref.read(authRepositoryProvider).updateProfile(
            name: name,
            email: email,
            image: image,
          );
      return Authenticated(user);
    });
  }
}
