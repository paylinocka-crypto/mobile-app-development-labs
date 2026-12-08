import 'package:flutter/material.dart';

typedef FormContent = Widget Function(
  BuildContext context,
  GlobalKey<FormState> formKey,
  List<TextEditingController> controllers,
);

/// Owns the controllers for a single mounted form.
class FormControllers extends StatefulWidget {
  const FormControllers({
    required this.initialValues,
    required this.builder,
    super.key,
  });

  final List<String> initialValues;
  final FormContent builder;

  @override
  State<FormControllers> createState() => _FormControllersState();
}

class _FormControllersState extends State<FormControllers> {
  final _formKey = GlobalKey<FormState>();
  late final _controllers = [
    for (final value in widget.initialValues)
      TextEditingController(text: value),
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _formKey, _controllers);
}
