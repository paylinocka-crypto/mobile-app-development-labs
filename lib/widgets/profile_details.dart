import 'package:flutter/material.dart';
import 'package:lab_02/domain/models/app_user.dart';

class ProfileDetails extends StatelessWidget {
  const ProfileDetails({
    required this.user,
    required this.loggingOut,
    required this.onLogout,
    required this.onFlashlight,
    this.error,
    super.key,
  });

  final AppUser user;
  final bool loggingOut;
  final VoidCallback onLogout;
  final VoidCallback onFlashlight;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Center(
                child: GestureDetector(
                  onLongPress: onFlashlight,
                  child: CircleAvatar(
                    radius: 43,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.person,
                      size: 48,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                user.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                user.email,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.badge_outlined),
                      title: const Text('Імʼя'),
                      subtitle: Text(user.name),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('Електронна пошта'),
                      subtitle: Text(user.email),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(error!, style: TextStyle(color: colors.error)),
                ),
              OutlinedButton.icon(
                onPressed: loggingOut ? null : onLogout,
                icon: loggingOut
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.logout),
                label: const Text('Вийти з акаунта'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
