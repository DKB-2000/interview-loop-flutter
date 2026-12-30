import 'package:flutter/foundation.dart';

import '../../../domain/models/app_exception.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_view_model.dart';

/// Fields of 02 and 03.
enum AuthField implements FormFieldKey {
  email('email'),
  password('password'),

  /// 03 only; checked on the device and never sent.
  passwordConfirmation(null);

  const AuthField(this.apiName);

  @override
  final String? apiName;
}

/// Why a request failed, when the reason is not shown on a field or in the
/// notice. Decides the SnackBar.
enum AuthSubmitFailure {
  /// No connection or timeout.
  offline,

  /// The server refused the values without saying which one: retrying the
  /// same request does not help.
  rejected,

  /// 5xx or anything unexpected.
  server,
}

/// Shared state of 02 로그인 and 03 회원가입.
///
/// Unlike [FormViewModel], fields are checked only on submit: an error clears
/// once its field is valid and does not come back while typing (handoff 01
/// "Validation & errors").
abstract class AuthFormViewModel extends ChangeNotifier {
  AuthFormViewModel() {
    submit = Command0(_submit);
  }

  /// Validates, then sends the request. On success the session state changes
  /// and the app replaces this screen.
  late final Command0<void> submit;

  static const emailMax = 254;
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  String _email = '';
  String _password = '';
  bool _passwordVisible = false;
  final _marked = <AuthField>{};
  Map<AuthField, String> _serverErrors = const {};
  AuthSubmitFailure? _failure;
  bool _disposed = false;

  String get email => _email;
  String get password => _password;
  bool get passwordVisible => _passwordVisible;
  bool get submitting => submit.running;

  /// The failure of the last request, or `null`.
  AuthSubmitFailure? get failure => _failure;

  /// Fields in display order.
  @protected
  List<AuthField> get fields;

  @protected
  FieldIssue? validate(AuthField field);

  @protected
  Future<Result<void>> send();

  /// Called when the values are valid, right before [send].
  @protected
  void requestStarted() {}

  /// Handles an error this screen shows in its own way; `true` when handled.
  @protected
  bool handleError(Exception error) => false;

  /// The issue to show under [field], or `null`.
  FieldIssue? issueFor(AuthField field) {
    if (_serverErrors[field] case final message?) return ServerIssue(message);
    return _marked.contains(field) ? validate(field) : null;
  }

  /// Whether the last [submit] stopped before sending anything.
  bool get failsValidation => _marked.isNotEmpty;

  AuthField? get firstFieldWithIssue {
    for (final field in fields) {
      if (hasIssue(field)) return field;
    }
    return null;
  }

  @protected
  bool hasIssue(AuthField field) => issueFor(field) != null;

  void setEmail(String value) {
    if (value == _email) return;
    _email = value;
    fieldChanged(AuthField.email);
  }

  void setPassword(String value) {
    if (value == _password) return;
    _password = value;
    fieldChanged(AuthField.password);
  }

  void togglePasswordVisible() {
    _passwordVisible = !_passwordVisible;
    notify();
  }

  @protected
  void fieldChanged(AuthField field) {
    _serverErrors = {..._serverErrors}..remove(field);
    _marked.removeWhere((field) => validate(field) == null);
    notify();
  }

  @protected
  void clearIssues() {
    _marked.clear();
    _serverErrors = const {};
  }

  @protected
  FieldIssue? validateEmail() {
    final value = _email.trim();
    if (value.isEmpty) return const RequiredIssue();
    if (value.length > emailMax) return const TooLongIssue(emailMax);
    return _emailPattern.hasMatch(value) ? null : const InvalidFormatIssue();
  }

  Future<Result<void>> _submit() async {
    clearIssues();
    _failure = null;
    _marked.addAll(fields.where((field) => validate(field) != null));
    if (_marked.isNotEmpty) {
      notify();
      return const Result.error(ValidationException());
    }
    _passwordVisible = false;
    requestStarted();
    notify();

    final result = await send();
    if (result case Error(:final error)) {
      if (!handleError(error)) _applyError(error);
      notify();
    }
    return result;
  }

  void _applyError(Exception error) {
    if (error is ValidationException) {
      _serverErrors = {
        for (final field in fields) field: ?error.fieldErrors[field.apiName],
      };
    }
    if (_serverErrors.isNotEmpty) return;
    _failure = switch (error) {
      NetworkException() => AuthSubmitFailure.offline,
      ValidationException() => AuthSubmitFailure.rejected,
      _ => AuthSubmitFailure.server,
    };
  }

  /// Notifies unless disposed (the screen is replaced on success).
  @protected
  void notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    submit.dispose();
    super.dispose();
  }
}
