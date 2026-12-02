import 'package:flutter/material.dart';
import 'package:lab_02/domain/validators/auth_validator.dart';
import 'package:lab_02/widgets/app_button.dart';
import 'package:lab_02/widgets/app_text_field.dart';

class LoginFormContent extends StatelessWidget {
  const LoginFormContent({
    required this.email,
    required this.password,
    required this.loading,
    required this.onSignIn,
    this.error,
    super.key,
  });

  final TextEditingController email;
  final TextEditingController password;
  final bool loading;
  final VoidCallback onSignIn;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.fitness_center, size: 72),
        const SizedBox(height: 16),
        Text(
          'SmartFit Weather',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text(
          'Плануй тренування '
          'відповідно до погоди',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),

        AppTextField(
          label: 'Електронна пошта',
          controller: email,
          validator: AuthValidator.validateEmail,
        ),

        const SizedBox(height: 16),

        AppTextField(
          label: 'Пароль',
          controller: password,
          validator: AuthValidator.validatePassword,
          obscureText: true,
        ),

        const SizedBox(height: 16),

        if (error != null)
          Text(
            error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),

        const SizedBox(height: 24),

        if (loading)
          const CircularProgressIndicator()
        else
          AppButton(text: 'Увійти', onPressed: onSignIn),

        const SizedBox(height: 12),

        TextButton(
          onPressed: loading
              ? null
              : () => Navigator.pushNamed(context, '/register'),
          child: const Text('Немає акаунта? Зареєструватися'),
        ),
      ],
    );
  }
}
