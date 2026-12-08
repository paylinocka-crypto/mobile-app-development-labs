import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab_02/data/workout_api.dart';
import 'package:lab_02/domain/models/workout.dart';

class WorkoutServerFixture {
  final workouts = <String, Map<String, Workout>>{};
  final requests = <String>[];
  String? getBody;
  int? status;
  String? failPostId;
  bool offline = false;

  WorkoutApi api() {
    final api = WorkoutApi(
      baseUrl: Uri.parse('http://api.test'),
      client: MockClient(_handle),
    );
    addTearDown(api.close);
    return api;
  }

  Future<http.Response> _handle(http.Request request) async {
    final segments = request.url.pathSegments;
    final user = segments[2];
    final id = segments.length > 4 ? segments.last : null;
    requests.add('${request.method} $user');
    if (offline) throw http.ClientException('offline');
    if (status != null) return http.Response('', status!);
    final collection = workouts.putIfAbsent(user, () => {});
    if (request.method == 'GET') {
      if (getBody != null) return http.Response(getBody!, 200);
      return _json(collection.values.map((item) => item.toJson()).toList());
    }
    if (request.method == 'DELETE') {
      final removed = collection.remove(id);
      return http.Response('', removed == null ? 404 : 204);
    }
    final item = Workout.fromJson(jsonDecode(utf8.decode(request.bodyBytes)));
    if (request.method == 'POST') {
      if (failPostId == item.id) return http.Response('', 500);
      if (collection.containsKey(item.id)) return http.Response('', 409);
      collection[item.id] = item;
      return _json(item.toJson(), 201);
    }
    if (!collection.containsKey(id)) return http.Response('', 404);
    collection[item.id] = item;
    return _json(item.toJson());
  }

  http.Response _json(Object payload, [int code = 200]) =>
      http.Response.bytes(utf8.encode(jsonEncode(payload)), code);
}
