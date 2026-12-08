import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/domain/models/app_user.dart';
import 'package:lab_02/domain/repositories/auth_repository.dart';
import 'package:lab_02/logic/auth/auth_state.dart';

const offlineSignInMessage =
    'Немає мережевого підключення. '
    'Для входу увімкніть Wi-Fi або мобільну мережу.';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(initialAuthState);

  final AuthRepository _repository;
  bool _running = false;

  Future<void> restore() => _run(
    AuthAction.restore,
    _repository.getCurrentUser,
    'Не вдалося перевірити авторизацію',
  );

  Future<void> signIn({required String email, required String password}) =>
      _run(AuthAction.signIn, () async {
        final user = await _repository.signIn(email: email, password: password);
        if (user == null) {
          throw const _AuthFailure('Неправильна електронна пошта або пароль');
        }
        return user;
      }, 'Не вдалося виконати вхід');

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) => _run(AuthAction.register, () async {
    await _repository.register(name: name, email: email, password: password);
    return state.user;
  }, 'Не вдалося створити акаунт');

  Future<void> signOut() => _run(AuthAction.signOut, () async {
    await _repository.signOut();
    return null;
  }, 'Не вдалося вийти з акаунта');

  Future<void> _run(
    AuthAction action,
    Future<AppUser?> Function() operation,
    String fallback,
  ) async {
    if (isClosed || _running) return;
    _running = true;
    final user = state.user;
    emit((
      user: user,
      action: action,
      busy: true,
      succeeded: false,
      error: null,
    ));
    try {
      final result = await operation();
      if (!isClosed) {
        emit((
          user: result,
          action: action,
          busy: false,
          succeeded: true,
          error: null,
        ));
      }
    } catch (error) {
      if (isClosed) return;
      emit((
        user: user,
        action: action,
        busy: false,
        succeeded: false,
        error: switch (error) {
          OfflineLoginException() => offlineSignInMessage,
          _AuthFailure(:final message) => message,
          FormatException(:final message) when action == AuthAction.register =>
            message,
          StateError(:final message) when action == AuthAction.register =>
            message.toString(),
          _ => fallback,
        },
      ));
    } finally {
      _running = false;
    }
  }
}

class _AuthFailure implements Exception {
  const _AuthFailure(this.message);

  final String message;
}
