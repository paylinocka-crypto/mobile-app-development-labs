import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/services/network_status_service.dart';

class NetworkCubit extends Cubit<bool?> {
  NetworkCubit(NetworkStatusService service) : super(service.current) {
    _subscription = service.changes.listen((value) {
      if (!isClosed) emit(value);
    });
    unawaited(service.start());
  }

  late final StreamSubscription<bool?> _subscription;

  @override
  Future<void> close() async {
    final closing = super.close();
    await _subscription.cancel();
    await closing;
  }
}
