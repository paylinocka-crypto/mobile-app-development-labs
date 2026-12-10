import 'package:lab_02/domain/models/app_user.dart';
import 'package:lab_02/domain/repositories/auth_repository.dart';

// Репозиторій, який перевіряє мережу перед авторизацією.
class NetworkAwareAuthRepository implements AuthRepository {
  NetworkAwareAuthRepository({
    required this.delegate,
    required this.checkNetwork,
  });

  final AuthRepository delegate;
  final Future<bool?> Function() checkNetwork;

  // Реєстрація через основний репозиторій.
  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) {
    return delegate.register(name: name, email: email, password: password);
  }

  // Новий вхід дозволений лише за наявності мережі.
  @override
  Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    final isConnected = await checkNetwork();

    if (isConnected != true) {
      throw const OfflineLoginException();
    }

    return delegate.signIn(email: email, password: password);
  }

  // Автологін працює без мережі.
  @override
  Future<AppUser?> getCurrentUser() {
    return delegate.getCurrentUser();
  }

  // Завершення сесії працює навіть офлайн.
  @override
  Future<void> signOut() {
    return delegate.signOut();
  }
}
