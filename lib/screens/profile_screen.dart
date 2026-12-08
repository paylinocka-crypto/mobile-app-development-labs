import 'package:flutter/material.dart';
import 'package:lab_02/domain/models/app_user.dart';
import 'package:lab_02/domain/repositories/auth_repository.dart';
import 'package:lab_02/widgets/profile_details.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({required this.authRepository, super.key});

  final AuthRepository authRepository;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final Future<AppUser?> _userFuture;
  bool _loggingOut = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _userFuture = widget.authRepository.getCurrentUser();
  }

  // ЛР4: спочатку запитуємо підтвердження виходу.
  Future<void> _logout() async {
    if (_loggingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Вийти з акаунта?'),
          content: const Text(
            'Ви впевнені, що хочете завершити поточну сесію?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Скасувати'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Вийти'),
            ),
          ],
        );
      },
    );

    // Якщо користувач скасував дію, сесія зберігається.
    if (!mounted || confirmed != true) return;

    setState(() {
      _loggingOut = true;
      _error = null;
    });

    try {
      await widget.authRepository.signOut();

      if (!mounted) return;

      // Після підтвердження повертаємося до входу.
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'Не вдалося вийти з акаунта';
        _loggingOut = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мій профіль')),
      body: SafeArea(
        child: FutureBuilder<AppUser?>(
          future: _userFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Center(
                child: Text('Не вдалося завантажити профіль'),
              );
            }

            final user = snapshot.data;

            if (user == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Користувач не авторизований'),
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
              );
            }

            return ProfileDetails(
              user: user,
              loggingOut: _loggingOut,
              onLogout: _logout,
              error: _error,
            );
          },
        ),
      ),
    );
  }
}
