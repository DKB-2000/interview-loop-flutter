import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../utils/result.dart';
import '../../core/forms/form_view_model.dart';
import 'auth_form_view_model.dart';

/// View model for 03 회원가입.
class SignUpViewModel extends AuthFormViewModel {
  SignUpViewModel({required this._authRepository});

  final AuthRepository _authRepository;

  static const passwordMin = 8;
  static const passwordMax = 64;

  String _confirmation = '';
  bool _emailTaken = false;

  String get confirmation => _confirmation;

  /// 409: the email already has an account. Until the email is edited.
  bool get emailTaken => _emailTaken;

  void setConfirmation(String value) {
    if (value == _confirmation) return;
    _confirmation = value;
    fieldChanged(AuthField.passwordConfirmation);
  }

  @override
  List<AuthField> get fields => AuthField.values;

  @override
  FieldIssue? validate(AuthField field) => switch (field) {
    AuthField.email => validateEmail(),
    AuthField.password =>
      password.isEmpty
          ? const RequiredIssue()
          : password.length < passwordMin || password.length > passwordMax
          ? const InvalidFormatIssue()
          : null,
    AuthField.passwordConfirmation =>
      _confirmation.isEmpty
          ? const RequiredIssue()
          : _confirmation != password
          ? const InvalidFormatIssue()
          : null,
  };

  @override
  bool hasIssue(AuthField field) =>
      (field == AuthField.email && _emailTaken) || super.hasIssue(field);

  @override
  void fieldChanged(AuthField field) {
    if (field == AuthField.email) _emailTaken = false;
    super.fieldChanged(field);
  }

  @override
  void requestStarted() => _emailTaken = false;

  @override
  Future<Result<void>> send() =>
      _authRepository.signUp(email: email, password: password);

  @override
  bool handleError(Exception error) {
    if (error is! ConflictException) return false;
    _emailTaken = true;
    return true;
  }
}
