import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkStatusService {
  NetworkStatusService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  final _changes = StreamController<bool?>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Future<bool?>? _refreshing;
  bool? _current;
  bool _started = false;
  bool _disposed = false;
  int _revision = 0;

  bool? get current => _current;
  Stream<bool?> get changes => _changes.stream;

  static bool hasNetworkInterface(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);

  Future<void> start() async {
    if (_disposed || _started) return;
    _started = true;
    try {
      _subscription = _connectivity.onConnectivityChanged.listen(
        (results) => _publish(hasNetworkInterface(results)),
        onError: (Object error) => _publish(null),
      );
    } catch (_) {
      _publish(null);
    }
    await refresh();
  }

  Future<bool?> refresh() {
    if (_disposed) return Future<bool?>.value();
    return _refreshing ??= _check().whenComplete(() {
      _refreshing = null;
    });
  }

  Future<bool?> _check() async {
    final revision = _revision;
    bool? result;
    try {
      result = hasNetworkInterface(await _connectivity.checkConnectivity());
    } catch (_) {
      result = null;
    }
    if (_disposed) return null;
    if (revision == _revision) _publish(result);
    return _current;
  }

  void _publish(bool? value) {
    if (_disposed) return;
    _revision++;
    if (_current == value) return;
    _current = value;
    _changes.add(value);
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _subscription?.cancel();
    await _changes.close();
  }
}
