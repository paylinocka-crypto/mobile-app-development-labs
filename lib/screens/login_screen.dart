import 'package:flutter/material.dart';

import 'package:lab_02/data/network_aware_auth_repository.dart';
import 'package:lab_02/domain/repositories/auth_repository.dart';
import 'package:lab_02/widgets/login_form_content.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.authRepository, super.key});

  final AuthRepository authRepository;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_isLoading || _formKey.currentState?.validate() != true) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await widget.authRepository.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (user == null) {
        setState(() {
          _errorMessage = 'Неправильна електронна пошта або пароль';
        });
        return;
      }

      Navigator.pushReplacementNamed(context, '/dashboard');
    } on OfflineLoginException {
      // ЛР4: повідомляємо про відсутність мережі.
      if (!mounted) return;

      const message =
          'Немає мережевого підключення. '
          'Для входу увімкніть Wi-Fi або мобільну мережу.';

      setState(() {
        _errorMessage = message;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(message)));
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Не вдалося виконати вхід';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Form(
                key: _formKey,
                child: LoginFormContent(
                  email: _emailController,
                  password: _passwordController,
                  loading: _isLoading,
                  onSignIn: _signIn,
                  error: _errorMessage,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
