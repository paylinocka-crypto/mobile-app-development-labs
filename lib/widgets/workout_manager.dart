import 'package:flutter/material.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_collection.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';
import 'package:lab_02/widgets/workout_collection_view.dart';
import 'package:lab_02/widgets/workout_delete_dialog.dart';
import 'package:lab_02/widgets/workout_form_dialog.dart';

class WorkoutManager extends StatefulWidget {
  const WorkoutManager({
    required this.repository,
    required this.userId,
    super.key,
  });

  final WorkoutRepository repository;
  final String userId;

  @override
  State<WorkoutManager> createState() => _WorkoutManagerState();
}

class _WorkoutManagerState extends State<WorkoutManager> {
  late Future<WorkoutCollection> _workouts;
  bool _busy = false;
  bool _writing = false;
  String? _error;
  int _owner = 0;

  @override
  void initState() {
    super.initState();
    _workouts = _load();
  }

  @override
  void didUpdateWidget(covariant WorkoutManager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId ||
        oldWidget.repository != widget.repository) {
      _owner++;
      _busy = false;
      _writing = false;
      _error = null;
      _workouts = _load();
    }
  }

  Future<WorkoutCollection> _load() async {
    final repository = widget.repository;
    final userId = widget.userId;
    if (repository is SynchronizedWorkoutRepository) {
      return repository.loadWorkouts(userId);
    }
    return WorkoutCollection(await repository.getWorkouts(userId));
  }

  void _refresh() => setState(() {
    _error = null;
    _workouts = _load();
  });

  Future<void> _change(
    Future<bool> Function(int owner) action,
    String errorMessage,
  ) async {
    if (_busy) return;
    final owner = _owner;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (await action(owner) && _isCurrent(owner)) _refresh();
    } catch (error) {
      if (_isCurrent(owner)) {
        setState(() => _error = workoutErrorMessage(error, errorMessage));
      }
    } finally {
      if (_isCurrent(owner)) {
        setState(() {
          _busy = false;
          _writing = false;
        });
      }
    }
  }

  bool _isCurrent(int owner) => mounted && _owner == owner;

  Future<void> _save([Workout? existing]) => _change((owner) async {
    final input = await showDialog<WorkoutInput>(
      context: context,
      builder: (context) => WorkoutFormDialog(workout: existing),
    );
    if (input == null || !_isCurrent(owner)) return false;
    setState(() => _writing = true);

    if (existing == null) {
      await widget.repository.addWorkout(
        widget.userId,
        Workout(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          title: input.title,
          reason: input.reason,
        ),
      );
    } else {
      final edited = existing.copyWith(
        title: input.title,
        reason: input.reason,
      );
      await widget.repository.updateWorkout(widget.userId, edited);
    }
    return true;
  }, 'Не вдалося зберегти тренування.');

  Future<void> _delete(Workout workout) => _change((owner) async {
    final confirmed = await confirmWorkoutDeletion(context, workout);
    if (confirmed != true || !_isCurrent(owner)) return false;
    setState(() => _writing = true);
    await widget.repository.deleteWorkout(widget.userId, workout.id);
    return true;
  }, 'Не вдалося видалити тренування.');

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      WorkoutManagerHeader(
        onRefresh: _busy ? null : _refresh,
        onAdd: _busy ? null : _save,
      ),
      const SizedBox(height: 14),
      if (_writing) const LinearProgressIndicator(),
      if (_error != null)
        Text(
          _error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      WorkoutCollectionView(
        future: _workouts,
        onRefresh: _busy ? null : _refresh,
        onEdit: _busy ? null : _save,
        onDelete: _busy ? null : _delete,
      ),
    ],
  );
}
