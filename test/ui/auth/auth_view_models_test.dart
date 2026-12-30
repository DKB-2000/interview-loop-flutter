import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/auth.dart';
import 'package:interview_loop/ui/auth/view_models/auth_form_view_model.dart';
import 'package:interview_loop/ui/auth/view_models/login_view_model.dart';
import 'package:interview_loop/ui/auth/view_models/sign_up_view_model.dart';
import 'package:interview_loop/ui/core/forms/form_view_model.dart';

import '../../testing/fakes.dart';

void main() {
  late FakeAuthRepository auth;

  LoginViewModel login() {
    final viewModel = LoginViewModel(authRepository: auth);
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  SignUpViewModel signUp() {
    final viewModel = SignUpViewModel(authRepository: auth);
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  setUp(() => auth = FakeAuthRepository());

  group('login', () {
    test('the sign-out reason decides the notice and the prefill', () {
      const none = AuthState.signedOut(SignOutReason.none);
      const expired = AuthState.signedOut(SignOutReason.sessionExpired);
      const storage = AuthState.signedOut(SignOutReason.storageError);
      const delete = AuthState.signedOut(SignOutReason.deleteNeedsLogin);
      const unconfirmed = AuthState.signedOut(
        SignOutReason.deleteNeedsLogin,
        deletionUnconfirmed: true,
      );
      const deleted = AuthState.signedOut(SignOutReason.accountDeleted);
      final expected = <AuthState, (LoginNotice?, String)>{
        none: (null, ''),
        expired: (LoginNotice.sessionExpired, 'a@b.co'),
        storage: (LoginNotice.storageError, ''),
        delete: (LoginNotice.deleteNeedsLogin, 'a@b.co'),
        unconfirmed: (LoginNotice.deleteUnconfirmed, 'a@b.co'),
        deleted: (null, ''),
      };
      for (final MapEntry(key: state, value: (notice, email))
          in expected.entries) {
        auth = FakeAuthRepository(initial: state, savedEmail: 'a@b.co');
        final viewModel = login();
        expect(viewModel.notice, notice, reason: '$state');
        expect(viewModel.email, email, reason: '$state');
      }
    });

    test('checks on submit only; an error clears when valid and does not '
        'come back while typing', () async {
      final viewModel = login()..setEmail('a@b');
      expect(viewModel.issueFor(AuthField.email), isNull);

      await viewModel.submit.execute();
      expect(auth.credentials, isEmpty);
      expect(viewModel.issueFor(AuthField.email), isA<InvalidFormatIssue>());
      expect(viewModel.issueFor(AuthField.password), isA<RequiredIssue>());

      viewModel.setEmail('a@b.co');
      expect(viewModel.issueFor(AuthField.email), isNull);
      viewModel.setEmail('a@b');
      expect(viewModel.issueFor(AuthField.email), isNull);
      expect(viewModel.issueFor(AuthField.password), isA<RequiredIssue>());
    });

    test('email rules', () async {
      Future<FieldIssue?> issue(String email) async {
        final viewModel = login()..setEmail(email);
        await viewModel.submit.execute();
        return viewModel.issueFor(AuthField.email);
      }

      expect(await issue('   '), isA<RequiredIssue>());
      expect(await issue('a b@c.de'), isA<InvalidFormatIssue>());
      expect(await issue('${'a' * 250}@b.co'), isA<TooLongIssue>());
      expect(await issue(' a@b.co '), isNull);
    });

    test('a short password is sent, unchanged', () async {
      final viewModel = login()
        ..setEmail('a@b.co')
        ..setPassword(' x ');
      await viewModel.submit.execute();
      expect(auth.credentials.single.password, ' x ');
    });

    test('401: only the notice; the next request removes it', () async {
      auth.loginError = const UnauthorizedException();
      final viewModel = login()
        ..setEmail('a@b.co')
        ..setPassword('wrong')
        ..togglePasswordVisible();

      await viewModel.submit.execute();
      expect(viewModel.notice, LoginNotice.wrongCredentials);
      expect(viewModel.failure, isNull);
      expect(viewModel.firstFieldWithIssue, isNull);
      expect(viewModel.password, 'wrong');
      expect(viewModel.passwordVisible, isFalse);

      viewModel.setPassword('');
      await viewModel.submit.execute(); // Invalid: no request yet.
      expect(viewModel.notice, LoginNotice.wrongCredentials);

      auth.loginError = const NetworkException();
      viewModel.setPassword('other');
      await viewModel.submit.execute();
      expect(viewModel.notice, isNull);
      expect(viewModel.failure, AuthSubmitFailure.offline);
    });

    test('400: known keys go to fields, otherwise a failure', () async {
      final viewModel = login()
        ..setEmail('a@b.co')
        ..setPassword('password');
      auth.loginError = const ValidationException(
        fieldErrors: {'email': '서버 문구', 'other': 'x'},
      );
      await viewModel.submit.execute();
      expect(
        (viewModel.issueFor(AuthField.email)! as ServerIssue).message,
        '서버 문구',
      );
      expect(viewModel.failure, isNull);
      viewModel.setEmail('c@d.co');
      expect(viewModel.issueFor(AuthField.email), isNull);

      auth.loginError = const ValidationException(fieldErrors: {'other': 'x'});
      await viewModel.submit.execute();
      expect(viewModel.failure, AuthSubmitFailure.rejected);

      auth.loginError = const ServerException(statusCode: 429);
      await viewModel.submit.execute();
      expect(viewModel.failure, AuthSubmitFailure.server);
    });
  });

  group('sign-up', () {
    test('password 8 to 64 characters; confirmation must match', () async {
      Future<(FieldIssue?, FieldIssue?)> issues(
        String password,
        String confirmation,
      ) async {
        final viewModel = signUp()
          ..setEmail('a@b.co')
          ..setPassword(password)
          ..setConfirmation(confirmation);
        await viewModel.submit.execute();
        return (
          viewModel.issueFor(AuthField.password),
          viewModel.issueFor(AuthField.passwordConfirmation),
        );
      }

      final (empty, emptyConfirmation) = await issues('', '');
      expect(empty, isA<RequiredIssue>());
      expect(emptyConfirmation, isA<RequiredIssue>());
      for (final (length, valid) in [(7, false), (8, true), (64, true)]) {
        final (issue, _) = await issues('a' * length, 'a' * length);
        expect(issue == null, valid, reason: '$length');
      }
      expect((await issues('a' * 65, 'a' * 65)).$1, isA<InvalidFormatIssue>());
      expect(
        (await issues('password', 'password ')).$2,
        isA<InvalidFormatIssue>(),
      );
    });

    test('a mismatch clears when either password field changes', () async {
      final viewModel = signUp()
        ..setEmail('a@b.co')
        ..setPassword('password1')
        ..setConfirmation('password2');
      await viewModel.submit.execute();
      expect(viewModel.firstFieldWithIssue, AuthField.passwordConfirmation);

      viewModel.setPassword('password2');
      expect(viewModel.firstFieldWithIssue, isNull);
    });

    test('409 marks the email until it is edited', () async {
      auth.signUpError = const ConflictException();
      final viewModel = signUp()
        ..setEmail('a@b.co')
        ..setPassword('password')
        ..setConfirmation('password');
      await viewModel.submit.execute();

      expect(viewModel.emailTaken, isTrue);
      expect(viewModel.firstFieldWithIssue, AuthField.email);
      expect(viewModel.failure, isNull);
      viewModel.setEmail('c@d.co');
      expect(viewModel.emailTaken, isFalse);
    });
  });
}
