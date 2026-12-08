import 'package:flutter/material.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_collection.dart';
import 'package:lab_02/logic/workouts/workout_state.dart';
import 'package:lab_02/widgets/workout_empty_state.dart';
import 'package:lab_02/widgets/workout_list_item.dart';

class WorkoutCollectionView extends StatelessWidget {
  const WorkoutCollectionView({
    required this.state,
    required this.onRefresh,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final WorkoutState state;
  final VoidCallback? onRefresh;
  final ValueChanged<Workout>? onEdit;
  final ValueChanged<Workout>? onDelete;

  @override
  Widget build(BuildContext context) {
    switch (state.phase) {
      case WorkoutPhase.initial:
      case WorkoutPhase.loading:
        return const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        );
      case WorkoutPhase.error:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            TextButton(
              onPressed: onRefresh,
              child: const Text('Спробувати ще раз'),
            ),
          ],
        );
      case WorkoutPhase.loaded:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.source == WorkoutSource.cache)
              const Text('Показано збережену копію тренувань.')
            else if (state.source == WorkoutSource.legacy)
              const Text(
                'Показано локальні тренування. Очікується перенесення.',
              ),
            if (state.warning case final warning?) Text(warning),
            if (state.workouts.isEmpty)
              const WorkoutEmptyState()
            else
              for (final workout in state.workouts)
                WorkoutListItem(
                  workout: workout,
                  onEdit: onEdit == null ? null : () => onEdit!(workout),
                  onDelete: onDelete == null ? null : () => onDelete!(workout),
                ),
          ],
        );
    }
  }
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
