import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/logic/workouts/workout_cubit.dart';
import 'package:lab_02/logic/workouts/workout_state.dart';
import 'package:lab_02/widgets/workout_collection_view.dart';
import 'package:lab_02/widgets/workout_delete_dialog.dart';
import 'package:lab_02/widgets/workout_form_dialog.dart';

class WorkoutManager extends StatelessWidget {
  const WorkoutManager({super.key});

  Future<void> _save(BuildContext context, [Workout? existing]) async {
    final cubit = context.read<WorkoutCubit>();
    final session = cubit.session;
    final input = await showDialog<WorkoutInput>(
      context: context,
      builder: (_) => WorkoutFormDialog(workout: existing),
    );
    if (!context.mounted || input == null || cubit.session != session) return;
    if (existing == null) {
      await cubit.add(title: input.title, reason: input.reason);
    } else {
      await cubit.edit(existing, title: input.title, reason: input.reason);
    }
  }

  Future<void> _delete(BuildContext context, Workout workout) async {
    final cubit = context.read<WorkoutCubit>();
    final session = cubit.session;
    final confirmed = await confirmWorkoutDeletion(context, workout);
    if (context.mounted && confirmed == true && cubit.session == session) {
      await cubit.delete(workout.id);
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<WorkoutCubit, WorkoutState>(
    builder: (context, state) {
      final cubit = context.read<WorkoutCubit>();
      final refresh = state.writing ? null : cubit.refresh;
      final enabled = state.canWrite;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WorkoutManagerHeader(
            onRefresh: refresh,
            onAdd: enabled ? () => _save(context) : null,
          ),
          const SizedBox(height: 14),
          if (state.writing) const LinearProgressIndicator(),
          if (state.writeError case final error?)
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          WorkoutCollectionView(
            state: state,
            onRefresh: refresh,
            onEdit: enabled ? (workout) => _save(context, workout) : null,
            onDelete: enabled ? (workout) => _delete(context, workout) : null,
          ),
        ],
      );
    },
  );
}
