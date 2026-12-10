import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/logic/auth/auth_cubit.dart';
import 'package:lab_02/logic/auth/auth_state.dart';
import 'package:lab_02/widgets/form_controllers.dart';
import 'package:lab_02/widgets/login_form_content.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthCubit, AuthState>(
    listenWhen: (_, state) => state.action == AuthAction.signIn && !state.busy,
    listener: (context, state) {
      if (ModalRoute.of(context)?.isCurrent != true) return;
      if (state.succeeded) {
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (_) => false);
      } else if (state.error == offlineSignInMessage) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text(offlineSignInMessage)));
      }
    },
    builder: (context, state) => Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: FormControllers(
                initialValues: const ['', ''],
                builder: (context, key, fields) => Form(
                  key: key,
                  child: LoginFormContent(
                    email: fields[0],
                    password: fields[1],
                    loading: state.busy,
                    error: state.action == AuthAction.signIn
                        ? state.error
                        : null,
                    onSignIn: () {
                      if (key.currentState?.validate() != true) return;
                      context.read<AuthCubit>().signIn(
                        email: fields[0].text,
                        password: fields[1].text,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
