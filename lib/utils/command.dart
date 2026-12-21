// Adapted from the Flutter architecture guide's Command pattern
// (https://docs.flutter.dev/app-architecture/case-study/ui-layer,
// Compass sample app).

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'result.dart';

typedef CommandAction0<T> = Future<Result<T>> Function();
typedef CommandAction1<T, A> = Future<Result<T>> Function(A);

/// Wraps a view model action and exposes its [running], [error] and
/// [completed] state so views can react without extra logic.
///
/// A command ignores [execute] calls while it is already running.
abstract class Command<T> extends ChangeNotifier {
  bool _running = false;
  Result<T>? _result;
  bool _disposed = false;

  /// Whether the action is running now.
  bool get running => _running;

  /// Whether the last run failed.
  bool get error => _result is Error;

  /// Whether the last run succeeded.
  bool get completed => _result is Ok;

  /// The result of the last run, or `null` before the first run / after
  /// [clearResult].
  Result<T>? get result => _result;

  /// Clears the last result (for example after showing a SnackBar).
  void clearResult() {
    _result = null;
    _notify();
  }

  Future<void> _execute(CommandAction0<T> action) async {
    if (_running) return;
    _running = true;
    _result = null;
    _notify();
    try {
      _result = await action();
    } finally {
      _running = false;
      _notify();
    }
  }

  // The owner may be disposed while an action is still in flight.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// A [Command] without arguments.
final class Command0<T> extends Command<T> {
  Command0(this._action);

  final CommandAction0<T> _action;

  /// Runs the action.
  Future<void> execute() => _execute(_action);
}

/// A [Command] with one argument.
final class Command1<T, A> extends Command<T> {
  Command1(this._action);

  final CommandAction1<T, A> _action;

  /// Runs the action with [argument].
  Future<void> execute(A argument) => _execute(() => _action(argument));
}
