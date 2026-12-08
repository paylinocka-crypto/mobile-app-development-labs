import 'package:lab_02/data/workout_cache.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:sqflite/sqflite.dart';

class SqliteWorkoutCache implements WorkoutCache {
  SqliteWorkoutCache({DatabaseFactory? factory, this._path})
    : _factory = factory ?? databaseFactory;

  final DatabaseFactory _factory;
  final String? _path;
  Future<Database>? _opening;

  Future<Database> _database() async {
    final opening = _opening ??= _open();
    try {
      return await opening;
    } catch (_) {
      if (identical(_opening, opening)) _opening = null;
      rethrow;
    }
  }

  Future<Database> _open() async => _factory.openDatabase(
    _path ?? '${await _factory.getDatabasesPath()}/smartfit_workouts.db',
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE workout_sync (
            user_id TEXT PRIMARY KEY, synced_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE workouts (
            user_id TEXT NOT NULL, id TEXT NOT NULL,
            title TEXT NOT NULL, reason TEXT NOT NULL,
            PRIMARY KEY (user_id, id)
          )
        ''');
      },
    ),
  );

  @override
  Future<WorkoutSnapshot?> read(String userId) async {
    final db = await _database();
    return db.transaction((tx) async {
      final sync = await tx.query(
        'workout_sync',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      if (sync.isEmpty) return null;
      final value = sync.single['synced_at'];
      if (value is! String) throw const FormatException('Invalid sync date');
      final time = DateTime.parse(value);
      final rows = await tx.query(
        'workouts',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'rowid',
      );
      return WorkoutSnapshot(rows.map(Workout.fromJson).toList(), time);
    });
  }

  @override
  Future<void> replace(String userId, WorkoutSnapshot snapshot) async {
    final db = await _database();
    await db.transaction((tx) async {
      final batch = tx.batch()
        ..delete('workouts', where: 'user_id = ?', whereArgs: [userId]);
      for (final workout in snapshot.workouts) {
        batch.insert('workouts', {'user_id': userId, ...workout.toJson()});
      }
      batch.insert('workout_sync', {
        'user_id': userId,
        'synced_at': snapshot.syncedAt.toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<bool> applyMutation(String userId, String id, Workout? workout) async {
    final db = await _database();
    return db.transaction((tx) async {
      final snapshot = await tx.query(
        'workout_sync',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      if (snapshot.isEmpty) return false;
      const where = 'user_id = ? AND id = ?';
      if (workout == null) {
        await tx.delete('workouts', where: where, whereArgs: [userId, id]);
      } else {
        final edited = await tx.update(
          'workouts',
          workout.toJson(),
          where: where,
          whereArgs: [userId, id],
        );
        if (edited == 0) {
          await tx.insert('workouts', {'user_id': userId, ...workout.toJson()});
        }
      }
      return true;
    });
  }

  Future<void> close() async {
    final opening = _opening;
    if (opening != null) await (await opening).close();
    _opening = null;
  }
}
