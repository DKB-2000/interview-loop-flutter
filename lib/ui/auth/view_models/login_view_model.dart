import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/auth.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_view_model.dart';
import 'auth_form_view_model.dart';

/// The notice above the login fields; one at a time.
enum LoginNotice {
  sessionExpired,
  storageError,
  deleteNeedsLogin,

  /// As [deleteNeedsLogin], but the account may already be deleted.
  deleteUnconfirmed,

  /// 401: the only one that is an error.
  wrongCredentials,
}

/// View model for 02 로그인. The notice and the prefilled email come from why
/// the last session ended (handoff 01 "Arriving at 02").
class LoginViewModel extends AuthFormViewModel {
  LoginViewModel({required this._authRepository}) {
    final state = _authRepository.state.value;
    _notice = switch (state.reason) {
      SignOutReason.none || SignOutReason.accountDeleted => null,
      SignOutReason.sessionExpired => LoginNotice.sessionExpired,
      SignOutReason.storageError => LoginNotice.storageError,
      SignOutReason.deleteNeedsLogin =>
        state.deletionUnconfirmed
            ? LoginNotice.deleteUnconfirmed
            : LoginNotice.deleteNeedsLogin,
    };
    // Not after a restart: the email is still stored then, but the login
    // screen starts empty without a reason.
    if (state.reason
        case SignOutReason.sessionExpired || SignOutReason.deleteNeedsLogin) {
      setEmail(_authRepository.savedEmail ?? '');
    }
  }

  final AuthRepository _authRepository;

  LoginNotice? _notice;

  LoginNotice? get notice => _notice;

  @override
  List<AuthField> get fields => const [AuthField.email, AuthField.password];

  /// The password length is not checked: a wrong password of any length gets
  /// the same answer.
  @override
  FieldIssue? validate(AuthField field) => switch (field) {
    AuthField.email => validateEmail(),
    _ => password.isEmpty ? const RequiredIssue() : null,
  };

  @override
  void requestStarted() => _notice = null;

  @override
  Future<Result<void>> send() =>
      _authRepository.login(email: email, password: password);

  @override
  bool handleError(Exception error) {
    if (error is! UnauthorizedException) return false;
    _notice = LoginNotice.wrongCredentials;
    return true;
  }

  /// Starts over with [email] ("이 이메일로 로그인" on 03).
  void useEmail(String email) {
    clearIssues();
    _notice = null;
    setPassword('');
    setEmail(email);
    notify();
  }
}
