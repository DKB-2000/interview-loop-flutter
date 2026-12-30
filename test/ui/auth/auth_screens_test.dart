import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/auth.dart';
import 'package:interview_loop/ui/auth/view_models/login_view_model.dart';
import 'package:interview_loop/ui/auth/view_models/sign_up_view_model.dart';
import 'package:interview_loop/ui/auth/widgets/login_screen.dart';
import 'package:interview_loop/ui/auth/widgets/sign_up_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';

final _policy = Uri.parse('https://example.com/privacy');

void main() {
  late FakeAuthRepository auth;
  late List<Uri> opened;
  late bool openResult;

  void useView(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Widget signUpScreen({Uri? policy}) {
    final viewModel = SignUpViewModel(authRepository: auth);
    addTearDown(viewModel.dispose);
    return SignUpScreen(
      viewModel: viewModel,
      privacyPolicyUrl: policy,
      openUrl: (uri) async {
        opened.add(uri);
        return openResult;
      },
    );
  }

  /// 02, with the real 03 behind "회원가입".
  Future<void> pumpLogin(
    WidgetTester tester, {
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    useView(tester);
    final viewModel = LoginViewModel(authRepository: auth);
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) => LoginScreen(
            viewModel: viewModel,
            onOpenSignUp: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<String>(builder: (_) => signUpScreen())),
          ),
        ),
        themeMode: themeMode,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpSignUp(
    WidgetTester tester, {
    Uri? policy,
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    useView(tester);
    await tester.pumpWidget(
      testApp(signUpScreen(policy: policy), themeMode: themeMode),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);
  TextField fieldOf(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label));
  Finder button(String label) => find.widgetWithText(FilledButton, label);

  Future<void> fillLogin(WidgetTester tester) async {
    await tester.enterText(field('이메일'), 'a@b.co');
    await tester.enterText(field('비밀번호'), 'password');
  }

  Future<void> fillSignUp(WidgetTester tester) async {
    await fillLogin(tester);
    await tester.enterText(field('비밀번호 확인'), 'password');
  }

  setUp(() {
    auth = FakeAuthRepository();
    opened = [];
    openResult = true;
  });

  group('02 로그인', () {
    testWidgets('default: no notice, app bar, autofocus or reset link', (
      tester,
    ) async {
      await pumpLogin(tester);

      expect(find.byType(AppBar), findsNothing);
      expect(find.text('interview-loop'), findsOneWidget);
      expect(find.textContaining('비밀번호 찾기'), findsNothing);
      expect(find.byIcon(Icons.info_outline), findsNothing);
      expect(tester.testTextInput.isVisible, isFalse);
      final password = fieldOf(tester, '비밀번호');
      expect(password.obscureText, isTrue);
      expect(password.enableSuggestions, isFalse);
      expect(password.autofillHints, [AutofillHints.password]);
    });

    testWidgets('an expired session shows the notice and the email', (
      tester,
    ) async {
      auth = FakeAuthRepository(
        initial: const AuthState.signedOut(SignOutReason.sessionExpired),
        savedEmail: 'user@example.com',
      );
      await pumpLogin(tester);

      expect(find.text('로그인이 만료되었어요'), findsOneWidget);
      expect(find.text('user@example.com'), findsOneWidget);
    });

    testWidgets('empty submit: both errors, focus on the first', (
      tester,
    ) async {
      await pumpLogin(tester);
      await tester.tap(button('로그인'));
      await tester.pumpAndSettle();

      expect(find.text('이메일을 입력하세요.'), findsOneWidget);
      expect(find.text('비밀번호를 입력하세요.'), findsOneWidget);
      expect(fieldOf(tester, '이메일').focusNode!.hasFocus, isTrue);
      expect(auth.credentials, isEmpty);
    });

    testWidgets('다음 skips the toggle; 완료 submits', (tester) async {
      await pumpLogin(tester);
      await tester.enterText(field('이메일'), 'a@b.co');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(fieldOf(tester, '비밀번호').focusNode!.hasFocus, isTrue);

      await tester.enterText(field('비밀번호'), 'password');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(auth.credentials.single, (email: 'a@b.co', password: 'password'));
    });

    testWidgets('while submitting: read-only, links off, one request', (
      tester,
    ) async {
      auth.gate = Completer();
      await pumpLogin(tester);
      await fillLogin(tester);
      await tester.tap(find.byTooltip('비밀번호 표시'));
      await tester.pump();
      expect(fieldOf(tester, '비밀번호').obscureText, isFalse);
      expect(find.byTooltip('비밀번호 숨기기'), findsOneWidget);

      await tester.tap(button('로그인'));
      await tester.pump();
      expect(find.text('로그인 중…'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(fieldOf(tester, '이메일').readOnly, isTrue);
      expect(fieldOf(tester, '비밀번호').obscureText, isTrue);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, '회원가입'))
            .onPressed,
        isNull,
      );
      await tester.tap(button('로그인 중…'));
      await tester.pump();
      expect(auth.credentials, hasLength(1));

      auth.gate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('401: error notice, values kept, no field error', (
      tester,
    ) async {
      auth.loginError = const UnauthorizedException();
      await pumpLogin(tester);
      await fillLogin(tester);
      await tester.tap(button('로그인'));
      await tester.pumpAndSettle();

      expect(find.text('이메일 또는 비밀번호가 맞지 않아요'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(fieldOf(tester, '비밀번호').controller!.text, 'password');
      expect(fieldOf(tester, '비밀번호').decoration!.errorText, isNull);
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('offline and 5xx: SnackBar with retry', (tester) async {
      auth.loginError = const NetworkException();
      await pumpLogin(tester);
      await fillLogin(tester);
      await tester.tap(button('로그인'));
      await tester.pumpAndSettle();
      expect(find.text('로그인하지 못했어요. 인터넷 연결을 확인해 주세요.'), findsOneWidget);

      auth.loginError = const ServerException(statusCode: 503);
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();
      expect(auth.credentials, hasLength(2));
      expect(find.text('로그인하지 못했어요. 잠시 후 다시 시도해 주세요.'), findsOneWidget);
    });

    testWidgets('03 pops back to the typed values', (tester) async {
      await pumpLogin(tester);
      await fillLogin(tester);
      await tester.tap(find.widgetWithText(TextButton, '회원가입'));
      await tester.pumpAndSettle();
      expect(find.byType(SignUpScreen), findsOneWidget);
      expect(fieldOf(tester, '이메일').controller!.text, isEmpty);

      await tester.tap(find.widgetWithText(TextButton, '로그인'));
      await tester.pumpAndSettle();
      expect(find.byType(SignUpScreen), findsNothing);
      expect(fieldOf(tester, '이메일').controller!.text, 'a@b.co');
      expect(fieldOf(tester, '비밀번호').controller!.text, 'password');
    });

    testWidgets('이 이메일로 로그인: the email from 03, an empty password and no '
        'notice', (tester) async {
      auth = FakeAuthRepository(
        initial: const AuthState.signedOut(SignOutReason.sessionExpired),
        savedEmail: 'old@example.com',
      )..signUpError = const ConflictException();
      await pumpLogin(tester);
      await tester.enterText(field('비밀번호'), 'typed');
      await tester.tap(find.widgetWithText(TextButton, '회원가입'));
      await tester.pumpAndSettle();
      await fillSignUp(tester);
      await tester.tap(button('가입하기'));
      await tester.pumpAndSettle();
      expect(find.text('이미 가입된 이메일이에요.'), findsOneWidget);

      await tester.tap(find.text('이 이메일로 로그인'));
      await tester.pumpAndSettle();
      expect(find.byType(SignUpScreen), findsNothing);
      expect(fieldOf(tester, '이메일').controller!.text, 'a@b.co');
      expect(fieldOf(tester, '비밀번호').controller!.text, isEmpty);
      expect(find.text('로그인이 만료되었어요'), findsNothing);
    });
  });

  group('03 회원가입', () {
    testWidgets('one toggle for both passwords; no privacy link without a '
        'URL', (tester) async {
      await pumpSignUp(tester);
      expect(find.textContaining('개인정보'), findsNothing);

      await tester.tap(find.byTooltip('비밀번호와 비밀번호 확인 표시'));
      await tester.pump();
      expect(fieldOf(tester, '비밀번호').obscureText, isFalse);
      expect(fieldOf(tester, '비밀번호 확인').obscureText, isFalse);
      expect(find.byTooltip('비밀번호와 비밀번호 확인 숨기기'), findsOneWidget);
    });

    testWidgets('the privacy link opens the URL; a failure shows a SnackBar', (
      tester,
    ) async {
      openResult = false;
      await pumpSignUp(tester, policy: _policy);
      await tester.tap(find.text('개인정보처리방침 보기'));
      await tester.pumpAndSettle();
      expect(opened, [_policy]);
      expect(find.text('링크를 열지 못했어요'), findsOneWidget);
    });

    testWidgets('invalid input marks every field', (tester) async {
      await pumpSignUp(tester);
      await tester.enterText(field('이메일'), 'haneul.dev@');
      await tester.enterText(field('비밀번호'), 'short');
      await tester.enterText(field('비밀번호 확인'), 'other');
      await tester.tap(button('가입하기'));
      await tester.pumpAndSettle();

      expect(find.text('올바른 이메일 주소를 입력하세요.'), findsOneWidget);
      expect(find.text('비밀번호는 8자 이상 64자 이하로 입력하세요.'), findsOneWidget);
      expect(find.text('비밀번호가 서로 달라요.'), findsOneWidget);
      expect(fieldOf(tester, '이메일').focusNode!.hasFocus, isTrue);
      expect(auth.credentials, isEmpty);
    });

    testWidgets('back is blocked while submitting; leaving hides the retry', (
      tester,
    ) async {
      auth
        ..gate = Completer()
        ..signUpError = const NetworkException();
      await pumpLogin(tester);
      await tester.tap(find.widgetWithText(TextButton, '회원가입'));
      await tester.pumpAndSettle();
      await fillSignUp(tester);
      await tester.tap(button('가입하기'));
      await tester.pump();
      expect(find.text('가입하는 중…'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SignUpScreen), findsOneWidget);

      auth.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('가입하지 못했어요. 인터넷 연결을 확인해 주세요.'), findsOneWidget);
      await tester.tap(find.byTooltip('뒤로'));
      await tester.pumpAndSettle();
      expect(find.byType(SignUpScreen), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('02 and 03 follow a11y guidelines ($mode)', (tester) async {
      final handle = tester.ensureSemantics();
      Future<void> check() async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      auth.loginError = const UnauthorizedException();
      await pumpLogin(tester, themeMode: mode);
      await fillLogin(tester);
      await tester.tap(button('로그인'));
      await tester.pumpAndSettle();
      await check();

      auth.signUpError = const ConflictException();
      await pumpSignUp(tester, policy: _policy, themeMode: mode);
      await fillSignUp(tester);
      await tester.tap(button('가입하기'));
      await tester.pumpAndSettle();
      await check();
      handle.dispose();
    });
  }

  testWidgets('02 and 03 survive 200 % text on a small screen', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpLogin(tester);
    tester.view.physicalSize = const Size(960, 1700);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await pumpSignUp(tester, policy: _policy);
    tester.view.physicalSize = const Size(960, 1700);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
