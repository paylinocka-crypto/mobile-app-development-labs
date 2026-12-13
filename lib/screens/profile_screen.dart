import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/logic/auth/auth_cubit.dart';
import 'package:lab_02/logic/auth/auth_state.dart';
import 'package:lab_02/logic/flashlight/flashlight_cubit.dart';
import 'package:lab_02/widgets/profile_details.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Вийти з акаунта?'),
        content: const Text('Ви впевнені, що хочете завершити поточну сесію?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Вийти'),
          ),
        ],
      ),
    );
    if (context.mounted && confirmed == true) {
      await context.read<AuthCubit>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthCubit, AuthState>(
    listenWhen: (_, state) =>
        state.action == AuthAction.signOut && state.succeeded,
    listener: (context, state) {
      if (ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
      }
    },
    builder: (context, state) {
      final user = state.user;
      final signingOut = state.action == AuthAction.signOut;
      return Scaffold(
        appBar: AppBar(title: const Text('Мій профіль')),
        body: BlocListener<FlashlightCubit, FlashlightState>(
          listenWhen: (_, state) => state.message != null,
          listener: (context, state) {
            if (ModalRoute.of(context)?.isCurrent != true) return;
            ScaffoldMessenger.of(context)
              ..clearSnackBars()
              ..showSnackBar(SnackBar(content: Text(state.message!)));
          },
          child: SafeArea(
            child: user == null
                ? const Center(child: Text('Користувач не авторизований'))
                : ProfileDetails(
                    user: user,
                    loggingOut: signingOut && state.busy,
                    onLogout: () => _confirmLogout(context),
                    onFlashlight: context.read<FlashlightCubit>().toggle,
                    error: signingOut ? state.error : null,
                  ),
          ),
        ),
      );
    },
  );
}
