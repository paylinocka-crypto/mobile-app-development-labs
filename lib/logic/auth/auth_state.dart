import 'package:lab_02/domain/models/app_user.dart';

enum AuthAction { restore, signIn, register, signOut }

typedef AuthState = ({
  AppUser? user,
  AuthAction action,
  bool busy,
  bool succeeded,
  String? error,
});

const AuthState initialAuthState = (
  user: null,
  action: AuthAction.restore,
  busy: true,
  succeeded: false,
  error: null,
);
