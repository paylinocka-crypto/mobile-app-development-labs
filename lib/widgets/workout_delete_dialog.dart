import 'package:flutter/material.dart';
import 'package:lab_02/domain/models/workout.dart';

Future<bool?> confirmWorkoutDeletion(BuildContext context, Workout workout) =>
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Видалити тренування?'),
        content: Text('Тренування "${workout.title}" буде видалено.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
