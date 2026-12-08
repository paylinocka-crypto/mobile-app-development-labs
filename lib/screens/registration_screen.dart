import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/domain/validators/auth_validator.dart';
import 'package:lab_02/logic/auth/auth_cubit.dart';
import 'package:lab_02/logic/auth/auth_state.dart';
import 'package:lab_02/widgets/app_button.dart';
import 'package:lab_02/widgets/app_text_field.dart';
import 'package:lab_02/widgets/form_controllers.dart';
import 'package:lab_02/widgets/registration_password_fields.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocConsumer<AuthCubit, AuthState>(
    listenWhen: (_, state) =>
        state.action == AuthAction.register && state.succeeded,
    listener: (context, state) {
      if (ModalRoute.of(context)?.isCurrent != true) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Акаунт створено! Тепер увійдіть.')),
      );
      Navigator.pop(context);
    },
    builder: (context, state) {
      final error = state.action == AuthAction.register ? state.error : null;
      return Scaffold(
        appBar: AppBar(title: const Text('Реєстрація')),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 450),
                child: FormControllers(
                  initialValues: const ['', '', '', ''],
                  builder: (context, key, fields) => Form(
                    key: key,
                    child: Column(
                      children: [
                        const Icon(Icons.person_add, size: 64),
                        const SizedBox(height: 16),
                        Text(
                          'Створити акаунт',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 24),
                        AppTextField(
                          label: 'Ім’я',
                          controller: fields[0],
                          validator: AuthValidator.validateName,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Електронна пошта',
                          controller: fields[1],
                          validator: AuthValidator.validateEmail,
                        ),
                        const SizedBox(height: 16),
                        RegistrationPasswordFields(
                          password: fields[2],
                          confirm: fields[3],
                        ),
                        const SizedBox(height: 16),
                        if (error != null)
                          Text(
                            error,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        const SizedBox(height: 16),
                        if (state.busy)
                          const CircularProgressIndicator()
                        else
                          AppButton(
                            text: 'Зареєструватися',
                            onPressed: () {
                              if (key.currentState?.validate() != true) return;
                              context.read<AuthCubit>().register(
                                name: fields[0].text,
                                email: fields[1].text,
                                password: fields[2].text,
                              );
                            },
                          ),
                        TextButton(
                          onPressed: state.busy
                              ? null
                              : () => Navigator.pop(context),
                          child: const Text('Вже є акаунт? Увійти'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
