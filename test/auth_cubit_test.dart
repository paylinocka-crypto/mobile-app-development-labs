import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/data/local_auth_repository.dart';
import 'package:lab_02/data/network_aware_auth_repository.dart';
import 'package:lab_02/domain/models/app_user.dart';
import 'package:lab_02/logic/auth/auth_cubit.dart';
import 'package:lab_02/logic/auth/auth_state.dart';

import 'support/navigation_fixture.dart';

const _email = 'demo@example.com';
const _password = 'Password123';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('restores local profile and signs out while offline', () async {
    final repository = FakeAuthRepository();
    await repository.signIn(email: _email, password: _password);
    final auth = AuthCubit(
      NetworkAwareAuthRepository(
        delegate: repository,
        checkNetwork: () async => false,
      ),
    );
    addTearDown(auth.close);
    expect(auth.state, initialAuthState);

    await auth.restore();
    expect(auth.state.user?.email, _email);
    expect(auth.state.succeeded, isTrue);

    await auth.signOut();
    expect(auth.state.user, isNull);
    await auth.signIn(email: _email, password: _password);
    expect(auth.state.error, offlineSignInMessage);
    expect(auth.state.user, isNull);
  });

  test(
    'registration does not leak a profile into the active session',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      final repository = LocalAuthRepository();
      await repository.register(
        name: 'Перший профіль',
        email: _email,
        password: _password,
      );
      final auth = AuthCubit(repository);
      addTearDown(auth.close);
      await auth.restore();
      await auth.signIn(email: _email, password: _password);
      final first = auth.state.user;
      expect(first?.email, _email);

      await auth.signOut();
      await auth.register(
        name: 'Інший профіль',
        email: 'another@example.test',
        password: _password,
      );
      expect(auth.state.action, AuthAction.register);
      expect(auth.state.succeeded, isTrue);
      expect(auth.state.user, isNull);

      await auth.signIn(email: 'another@example.test', password: 'invalid');
      expect(auth.state.error, 'Неправильна електронна пошта або пароль');
      expect(auth.state.user, isNull);
      await auth.signIn(email: 'another@example.test', password: _password);
      expect(auth.state.user?.email, 'another@example.test');
      expect(auth.state.user, isNot(first));
    },
  );

  test('a concurrent action cannot replace a pending restoration', () async {
    final restoring = Completer<AppUser?>();
    final auth = AuthCubit(_PendingAuth(restoring.future));
    final restore = auth.restore();
    expect(auth.state.busy, isTrue);
    await auth.signOut();
    expect(auth.state.action, AuthAction.restore);
    await auth.close();
    restoring.complete(
      const AppUser(id: 'saved', name: 'Профіль', email: _email),
    );
    await restore;
    expect(auth.state.user, isNull);
  });
}

class _PendingAuth extends FakeAuthRepository {
  _PendingAuth(this.pending);

  final Future<AppUser?> pending;

  @override
  Future<AppUser?> getCurrentUser() => pending;
}
