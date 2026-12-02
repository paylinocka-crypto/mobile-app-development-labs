import 'package:flutter/material.dart';

class WorkoutEmptyState extends StatelessWidget {
  const WorkoutEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(Icons.fitness_center_outlined, size: 32, color: colors.primary),
          const SizedBox(height: 10),
          const Text(
            'Тренувань поки немає',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          const Text(
            'Натисни «Додати», щоб створити перше.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
