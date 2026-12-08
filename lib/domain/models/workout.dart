class Workout {
  const Workout({required this.id, required this.title, required this.reason});

  final String id;
  final String title;
  final String reason;

  static final _identifier = RegExp(r'^[A-Za-z0-9_-]{1,128}$');

  static bool isValidId(String id) => _identifier.stringMatch(id) == id;

  factory Workout.fromJson(Object? json) {
    if (json
        case {
          'id': final String id,
          'title': final String title,
          'reason': final String reason,
        }
        when isValidId(id) &&
            title.trim().isNotEmpty &&
            reason.trim().isNotEmpty) {
      return Workout(id: id, title: title, reason: reason);
    }
    throw const FormatException('Invalid workout fields');
  }

  Map<String, String> toJson() => {'id': id, 'title': title, 'reason': reason};

  Workout copyWith({String? title, String? reason}) {
    return Workout(
      id: id,
      title: title ?? this.title,
      reason: reason ?? this.reason,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Workout &&
      id == other.id &&
      title == other.title &&
      reason == other.reason;

  @override
  int get hashCode => Object.hash(id, title, reason);
}
