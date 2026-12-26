import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class FakeConnectivity implements Connectivity {
  FakeConnectivity({bool online = true}) : _results = [_resultFor(online)];

  static ConnectivityResult _resultFor(bool online) =>
      online ? ConnectivityResult.wifi : ConnectivityResult.none;

  List<ConnectivityResult> _results;
  final _changes = StreamController<List<ConnectivityResult>>.broadcast();

  // Simule la perte ou le retour du réseau pendant un test.
  void setOnline(bool online) => emit([_resultFor(online)]);

  void emit(List<ConnectivityResult> results) {
    _results = results;
    _changes.add(results);
  }

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => _results;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => _changes.stream;
}
