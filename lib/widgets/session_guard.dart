import 'package:flutter/material.dart';
import 'package:lab_02/domain/models/app_user.dart';
import 'package:lab_02/domain/repositories/auth_repository.dart';
import 'package:lab_02/screens/login_screen.dart';

class SessionGuard extends StatefulWidget {
  const SessionGuard({
    required this.authRepository,
    required this.builder,
    super.key,
  });

  final AuthRepository authRepository;
  final WidgetBuilder builder;

  @override
  State<SessionGuard> createState() => _SessionGuardState();
}

class _SessionGuardState extends State<SessionGuard> {
  late Future<AppUser?> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = widget.authRepository.getCurrentUser();
  }

  @override
  void didUpdateWidget(covariant SessionGuard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.authRepository != widget.authRepository) {
      _userFuture = widget.authRepository.getCurrentUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppUser?>(
      future: _userFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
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
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/login',
                          (route) => false,
                        );
                      },
                      child: const Text('До входу'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Без сесії показуємо екран входу.
        if (snapshot.data == null) {
          return LoginScreen(authRepository: widget.authRepository);
        }

        // Збережена сесія дозволяє відкрити екран.
        return widget.builder(context);
      },
    );
  }
}
