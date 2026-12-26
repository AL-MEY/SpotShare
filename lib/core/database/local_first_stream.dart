import 'dart:async';

import 'package:drift/drift.dart';
import 'package:spotshare/core/collection/list_equals.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/firebase_failure.dart';

// Une réponse de Firestore. isFromCache : le serveur ne l'a pas (encore) confirmée.
typedef RemoteAnswer<T> = ({T data, bool isFromCache});

// Ce que veut dire une lecture locale vide, d'après la dernière réponse de Firestore.
enum EmptyMeaning { reallyEmpty, notLoaded, keepWaiting }

// L'écran lit toujours Drift ; Firestore ne fait qu'écrire dans Drift (stale-while-revalidate).
// Les données déjà connues s'affichent donc tout de suite, avec ou sans réseau.
class LocalFirstStream<Row, T, Answer> {
  LocalFirstStream({
    required this._query,
    required this._toValue,
    required this._remote,
    required this._save,
    required this._emptyMeaning,
    this._grace = defaultGrace,
  });

  // Temps laissé au serveur pour confirmer un cache vide avant d'annoncer « pas chargé ».
  static const defaultGrace = Duration(seconds: 2);

  final Selectable<Row> _query;
  final T Function(List<Row> rows) _toValue;
  final Stream<Answer> _remote;
  final Future<void> Function(Answer answer) _save;
  final EmptyMeaning Function(Answer answer) _emptyMeaning;
  final Duration _grace;

  late final _controller = StreamController<T>(
    onListen: _start,
    onCancel: _stop,
  );
  final _subscriptions = <StreamSubscription<void>>[];
  Timer? _notLoadedTimer;
  EmptyMeaning _meaning = EmptyMeaning.keepWaiting;
  bool _hasShown = false;
  T? _shown;

  Stream<T> get stream => _controller.stream;

  void _start() {
    _subscriptions
      ..add(
        _query.watch().listen(
          (rows) => _onLocal(_toValue(rows)),
          onError: _onError,
        ),
      )
      ..add(_remote.asyncMap(_store).listen(_onLocal, onError: _onError));
  }

  Future<void> _stop() async {
    _notLoadedTimer?.cancel();
    await Future.wait([for (final s in _subscriptions) s.cancel()]);
  }

  // Relit la base après l'écriture : le sens d'un résultat vide et ce résultat vont ensemble.
  Future<T> _store(Answer answer) async {
    await _save(answer);
    final value = _toValue(await _query.get());
    _meaning = _emptyMeaning(answer);
    return value;
  }

  void _onLocal(T value) {
    if (!_isEmpty(value)) return _show(value);
    switch (_meaning) {
      case EmptyMeaning.keepWaiting:
        break;
      case EmptyMeaning.reallyEmpty:
        _show(value);
      case EmptyMeaning.notLoaded when _hasShown:
        _show(value);
      case EmptyMeaning.notLoaded:
        _notLoadedTimer ??= Timer(
          _grace,
          () => _controller.addError(const NetworkFailure()),
        );
    }
  }

  void _show(T value) {
    _notLoadedTimer?.cancel();
    _notLoadedTimer = null;
    if (_hasShown && _isSame(_shown, value)) return;
    _hasShown = true;
    _shown = value;
    _controller.add(value);
  }

  // Une erreur du serveur ne remplace pas des données déjà affichées.
  void _onError(Object error) {
    final failure = failureFrom(error);
    if (!_hasShown) _controller.addError(failure);
  }
}

bool _isEmpty(Object? value) =>
    value == null || value == false || (value is List && value.isEmpty);

bool _isSame(Object? a, Object? b) =>
    a is List && b is List ? listEquals(a, b) : a == b;
