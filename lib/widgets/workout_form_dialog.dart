import 'package:flutter/material.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/widgets/form_controllers.dart';
import 'package:lab_02/widgets/workout_form_fields.dart';

class WorkoutInput {
  const WorkoutInput({required this.title, required this.reason});

  final String title;
  final String reason;
}

class WorkoutFormDialog extends StatelessWidget {
  const WorkoutFormDialog({this.workout, super.key});

  final Workout? workout;

  @override
  Widget build(BuildContext context) => FormControllers(
    initialValues: [workout?.title ?? '', workout?.reason ?? ''],
    builder: _buildDialog,
  );

  Widget _buildDialog(
    BuildContext context,
    GlobalKey<FormState> formKey,
    List<TextEditingController> controllers,
  ) {
    final isEditing = workout != null;
    final colors = Theme.of(context).colorScheme;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isEditing
                            ? Icons.edit_note_rounded
                            : Icons.add_circle_outline,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEditing ? 'Редагувати тренування' : 'Нове тренування',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  isEditing
                      ? 'Зміни інформацію про своє тренування.'
                      : 'Додай тренування до свого списку.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),
                WorkoutFormFields(
                  title: controllers[0],
                  reason: controllers[1],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('Скасувати'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          if (formKey.currentState?.validate() != true) return;
                          Navigator.pop(
                            context,
                            WorkoutInput(
                              title: controllers[0].text.trim(),
                              reason: controllers[1].text.trim(),
                            ),
                          );
                        },
                        icon: Icon(
                          isEditing ? Icons.check : Icons.add,
                          size: 18,
                        ),
                        label: Text(isEditing ? 'Зберегти' : 'Додати'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
