import 'package:lab_02/domain/models/app_user.dart';
import 'package:lab_02/domain/repositories/auth_repository.dart';

// Тестовий репозиторій авторизації.
class FakeAuthRepository implements AuthRepository {
  int signInCalls = 0;

  AppUser? currentUser = const AppUser(
    id: 'user-1',
    name: 'Polina',
    email: 'polina@example.com',
  );

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return AppUser(id: 'new-user', name: name, email: email);
  }

  @override
  Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    currentUser = const AppUser(
      id: 'user-1',
      name: 'Polina',
      email: 'polina@example.com',
    );
    return currentUser;
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    return currentUser;
  }

  @override
  Future<void> signOut() async {
    currentUser = null;
  }
}
