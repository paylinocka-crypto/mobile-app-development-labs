import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/logic/auth/auth_cubit.dart';
import 'package:lab_02/logic/auth/auth_state.dart';
import 'package:lab_02/screens/login_screen.dart';

class SessionGuard extends StatelessWidget {
  const SessionGuard({required this.builder, super.key});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) {
      if (state.action == AuthAction.restore && state.busy) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (state.action == AuthAction.restore && state.error != null) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Не вдалося перевірити авторизацію',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/login',
                      (_) => false,
                    ),
                    child: const Text('До входу'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return state.user == null ? const LoginScreen() : builder(context);
    },
  );
}
