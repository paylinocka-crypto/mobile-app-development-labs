enum WorkoutFailureKind {
  invalidRequest,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  rateLimited,
  server,
  unexpectedStatus,
  timeout,
  transport,
  invalidData,
}

class WorkoutFailure implements Exception {
  const WorkoutFailure(this.kind, {this.status});

  final WorkoutFailureKind kind;
  final int? status;

  bool get canUseCache => switch (kind) {
    WorkoutFailureKind.rateLimited ||
    WorkoutFailureKind.server ||
    WorkoutFailureKind.timeout ||
    WorkoutFailureKind.transport ||
    WorkoutFailureKind.invalidData => true,
    _ => false,
  };

  String get message => switch (kind) {
    WorkoutFailureKind.invalidRequest => 'Перевірте дані тренування.',
    WorkoutFailureKind.unauthorized => 'Сервер вимагає авторизацію.',
    WorkoutFailureKind.forbidden => 'Сервер відхилив доступ до тренувань.',
    WorkoutFailureKind.notFound => 'Сервер не знайшов запитаний ресурс.',
    WorkoutFailureKind.conflict => 'Тренування з таким ID уже існує.',
    WorkoutFailureKind.rateLimited => 'Забагато запитів. Спробуйте пізніше.',
    WorkoutFailureKind.server => 'Сервер тимчасово не може виконати запит.',
    WorkoutFailureKind.unexpectedStatus => 'Сервер повернув статус $status.',
    WorkoutFailureKind.timeout => 'Сервер не відповів вчасно.',
    WorkoutFailureKind.transport => 'Немає зв’язку з сервером.',
    WorkoutFailureKind.invalidData => 'Сервер повернув некоректні дані.',
  };

  @override
  String toString() => message;
}

class WorkoutSyncFailure implements Exception {
  const WorkoutSyncFailure(this.failure, this.warning);

  final WorkoutFailure failure;
  final String warning;

  String get message => '${failure.message} $warning';
}
