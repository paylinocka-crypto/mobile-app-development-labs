import 'package:flutter/material.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_collection.dart';
import 'package:lab_02/domain/models/workout_failure.dart';
import 'package:lab_02/widgets/workout_empty_state.dart';
import 'package:lab_02/widgets/workout_list_item.dart';

String workoutErrorMessage(Object? error, String fallback) => switch (error) {
  WorkoutFailure(:final message) => message,
  WorkoutSyncFailure(:final message) => message,
  _ => fallback,
};

class WorkoutCollectionView extends StatelessWidget {
  const WorkoutCollectionView({
    required this.future,
    required this.onRefresh,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Future<WorkoutCollection> future;
  final VoidCallback? onRefresh;
  final ValueChanged<Workout>? onEdit;
  final ValueChanged<Workout>? onDelete;

  @override
  Widget build(BuildContext context) => FutureBuilder<WorkoutCollection>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final data = snapshot.data;
      if (data == null) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              workoutErrorMessage(
                snapshot.error,
                'Не вдалося завантажити тренування.',
              ),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            TextButton(
              onPressed: onRefresh,
              child: const Text('Спробувати ще раз'),
            ),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (data.source == WorkoutSource.cache)
            const Text('Показано збережену копію тренувань.')
          else if (data.source == WorkoutSource.legacy)
            const Text('Показано локальні тренування. Очікується перенесення.'),
          if (data.warning != null) Text(data.warning!),
          if (data.workouts.isEmpty)
            const WorkoutEmptyState()
          else
            for (final workout in data.workouts)
              WorkoutListItem(
                workout: workout,
                onEdit: onEdit == null ? null : () => onEdit!(workout),
                onDelete: onDelete == null ? null : () => onDelete!(workout),
              ),
        ],
      );
    },
  );
}

class WorkoutManagerHeader extends StatelessWidget {
  const WorkoutManagerHeader({
    required this.onRefresh,
    required this.onAdd,
    super.key,
  });

  final VoidCallback? onRefresh;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Expanded(
        child: Text(
          'Мої тренування',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      IconButton(
        tooltip: 'Оновити тренування',
        onPressed: onRefresh,
        icon: const Icon(Icons.refresh),
      ),
      FilledButton.icon(
        onPressed: onAdd,
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Додати'),
      ),
    ],
  );
}
