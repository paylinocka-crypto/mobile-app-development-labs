import 'package:flutter/material.dart';
import 'package:lab_02/domain/validators/auth_validator.dart';
import 'package:lab_02/widgets/app_text_field.dart';

class RegistrationPasswordFields extends StatelessWidget {
  const RegistrationPasswordFields({
    required this.password,
    required this.confirm,
    super.key,
  });

  final TextEditingController password;
  final TextEditingController confirm;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AppTextField(
        label: 'Пароль',
        controller: password,
        obscureText: true,
        validator: AuthValidator.validatePassword,
      ),
      const SizedBox(height: 16),
      AppTextField(
        label: 'Повторіть пароль',
        controller: confirm,
        obscureText: true,
        validator: (value) =>
            AuthValidator.validateConfirmPassword(value, password.text),
      ),
    ],
  );
}
