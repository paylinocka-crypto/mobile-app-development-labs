import 'package:flutter/material.dart';

class WorkoutFormFields extends StatelessWidget {
  const WorkoutFormFields({
    required this.title,
    required this.reason,
    super.key,
  });

  final TextEditingController title;
  final TextEditingController reason;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        TextFormField(
          controller: title,
          maxLength: 80,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: 'Назва тренування',
            hintText: 'Наприклад: Morning Run',
            prefixIcon: const Icon(Icons.fitness_center_outlined),
            counterText: '',
            filled: true,
            fillColor: colors.surfaceContainerLow,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Введіть назву тренування';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        TextFormField(
          controller: reason,
          maxLength: 240,
          minLines: 2,
          maxLines: 3,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            labelText: 'Опис тренування',
            hintText: 'Наприклад: Running for 30 minutes',
            alignLabelWithHint: true,
            counterText: '',
            filled: true,
            fillColor: colors.surfaceContainerLow,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Введіть опис тренування';
            }
            return null;
          },
        ),
      ],
    );
  }
}
