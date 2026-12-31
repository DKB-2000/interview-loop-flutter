import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/config/app_config.dart' as config;
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/application.dart';
import 'package:interview_loop/domain/models/application_query.dart';
import 'package:interview_loop/domain/models/auth.dart';
import 'package:interview_loop/ui/app.dart';
import 'package:interview_loop/ui/application_detail/widgets/application_detail_screen.dart';
import 'package:interview_loop/ui/auth/widgets/login_screen.dart';
import 'package:interview_loop/ui/auth/widgets/sign_up_screen.dart';
import 'package:interview_loop/ui/settings/widgets/delete_account_screen.dart';
import 'package:interview_loop/ui/shell/app_shell.dart';
import 'package:interview_loop/ui/weakness_note/view_models/weakness_note_view_model.dart';
import 'package:interview_loop/utils/result.dart';
import 'package:material_ui/material_ui.dart';

import '../testing/fakes.dart';
import '../testing/models.dart';

const _signedIn = AuthState.signedIn();
const _expired = AuthState.signedOut(SignOutReason.sessionExpired);

void main() {
  late FakeAuthRepository auth;
  late FakeApplicationRepository applications;
  late String company;

  Future<void> pumpApp(
    WidgetTester tester, {
    bool requireLogin = true,
    bool settle = true,
    FakeWeaknessNoteRepository? weakness,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      InterviewLoopApp(
        requireLogin: requireLogin,
        weaknessNote: weakness != null,
        dependencies: testDependencies(
          auth: auth,
          applications: applications,
          weakness: weakness,
        ),
      ),
    );
    settle ? await tester.pumpAndSettle() : await tester.pump();
  }

  Result<PagedList<Application>> page(String company) => Result.ok(
    PagedList(
      items: [testApplication(id: 1, companyName: company)],
      page: 0,
      hasNext: false,
      totalElements: 1,
    ),
  );

  Future<void> login(WidgetTester tester) async {
    await tester.enterText(find.widgetWithText(TextField, '이메일'), 'b@b.co');
    await tester.enterText(find.widgetWithText(TextField, '비밀번호'), 'password');
    await tester.tap(find.widgetWithText(FilledButton, '로그인'));
    await tester.pumpAndSettle();
  }

  setUp(() {
    company = '회사A';
    auth = FakeAuthRepository(initial: _signedIn);
    applications = FakeApplicationRepository(
      applications: [testApplication(id: 1)],
    )..listHandler = (_, _) async => page(company);
  });

  group('without the login requirement (default)', () {
    test('is the default until the backend has auth', () {
      expect(config.requireLogin, isFalse);
      expect(config.privacyPolicyUrl, isNull);
    });

    testWidgets('the app works as before: no login, no account section, no '
        'auth calls', (tester) async {
      auth = FakeAuthRepository();
      await pumpApp(tester, requireLogin: false);
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.text('회사A'), findsOneWidget);

      await tester.tap(find.text('설정'));
      await tester.pumpAndSettle();
      expect(find.text('정보'), findsOneWidget);
      expect(find.text('계정'), findsNothing);
      expect(auth.restoreCalls + auth.getAccountCalls, 0);

      auth.state.value = _expired;
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsNothing);
    });
  });

  group('with the login requirement', () {
    testWidgets('unknown: blank until the stored session is read', (
      tester,
    ) async {
      auth = FakeAuthRepository(initial: const AuthState.unknown())
        ..gate = Completer()
        ..restored = _signedIn;
      await pumpApp(tester);
      expect(auth.restoreCalls, 1);
      expect(find.byType(AppShell), findsNothing);
      expect(find.byType(LoginScreen), findsNothing);
      expect(applications.listCalls, isEmpty);

      auth.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(AppShell), findsOneWidget);
    });

    testWidgets('signed out: login, and no data is requested', (tester) async {
      auth = FakeAuthRepository();
      await pumpApp(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(AppShell), findsNothing);
      expect(applications.listCalls, isEmpty);
    });

    testWidgets('offline with a session stays signed in', (tester) async {
      applications.listHandler = (_, _) async =>
          const Result.error(NetworkException());
      await pumpApp(tester);
      expect(find.text('지원 내역을 불러오지 못했어요'), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });

    testWidgets('login opens 04 without a SnackBar and saves the password', (
      tester,
    ) async {
      auth = FakeAuthRepository();
      final autofill = <Object?>[];
      await pumpApp(tester);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.textInput,
        (call) async {
          if (call.method == 'TextInput.finishAutofillContext') {
            autofill.add(call.arguments);
          }
          return null;
        },
      );
      await login(tester);

      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('회사A'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      expect(autofill.first, isTrue); // Before the form's own cancel.
      expect(
        Navigator.of(tester.element(find.byType(AppShell))).canPop(),
        isFalse,
      );
    });

    testWidgets('sign-up opens 04 with a SnackBar', (tester) async {
      auth = FakeAuthRepository();
      await pumpApp(tester);
      await tester.tap(find.text('회원가입'));
      await tester.pumpAndSettle();
      for (final (label, text) in [
        ('이메일', 'a@b.co'),
        ('비밀번호', 'password'),
        ('비밀번호 확인', 'password'),
      ]) {
        await tester.enterText(find.widgetWithText(TextField, label), text);
      }
      await tester.tap(find.widgetWithText(FilledButton, '가입하기'));
      await tester.pumpAndSettle();

      expect(find.byType(SignUpScreen), findsNothing);
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.text('회원가입이 완료되었어요'), findsOneWidget);
    });

    testWidgets('an ended session removes pushed screens and dialogs; the '
        'next account sees only its own data', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('회사A'));
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationDetailScreen), findsOneWidget);
      unawaited(
        showDialog<void>(
          context: tester.element(find.byType(ApplicationDetailScreen)),
          builder: (_) => const AlertDialog(title: Text('열린 창')),
        ),
      );
      await tester.pumpAndSettle();

      auth
        ..savedEmail = 'a@a.co'
        ..state.value = _expired;
      await tester.pumpAndSettle();
      expect(find.text('로그인이 만료되었어요'), findsOneWidget);
      expect(find.text('a@a.co'), findsOneWidget);
      expect(find.text('열린 창'), findsNothing);
      expect(
        find.byType(ApplicationDetailScreen, skipOffstage: false),
        findsNothing,
      );
      expect(find.byType(AppShell, skipOffstage: false), findsNothing);

      company = '회사B';
      await login(tester);
      expect(find.text('회사B'), findsOneWidget);
      expect(find.text('회사A', skipOffstage: false), findsNothing);
      expect(
        find.byType(ApplicationDetailScreen, skipOffstage: false),
        findsNothing,
      );
    });

    testWidgets('a late answer of the old session is not shown', (
      tester,
    ) async {
      final late = Completer<Result<PagedList<Application>>>();
      applications.listHandler = (_, _) => late.future;
      await pumpApp(tester, settle: false);
      auth.state.value = _expired;
      await tester.pumpAndSettle();

      applications.listHandler = (_, _) async => page('회사B');
      await login(tester);
      late.complete(page('회사A'));
      await tester.pumpAndSettle();

      expect(find.text('회사B'), findsOneWidget);
      expect(find.text('회사A', skipOffstage: false), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('약점 노트 starts over with the next session', (tester) async {
      final weakness = FakeWeaknessNoteRepository(notes: testWeaknessNotes());
      await pumpApp(tester, weakness: weakness);
      await tester.tap(find.text('약점 노트'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('전체 6'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('전체 6'));
      await tester.pumpAndSettle();

      // Two taps: 준비 완료 is being saved and 준비 전 waits behind it.
      final save = Completer<Result<void>>();
      weakness.prepareHandler = (_, _) => save.future;
      await tester.tap(find.text('준비 완료로 표시').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('준비 완료').first);
      await tester.pumpAndSettle();
      expect(weakness.prepareCalls, [(1, true)]);
      expect(find.byType(SnackBar), findsOneWidget);

      auth.state.value = _expired;
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      await login(tester);
      weakness.notes = [testWeaknessNote(questionId: 90, content: 'B의 질문')];
      save.complete(const Result.error(NetworkException()));
      await tester.pumpAndSettle();
      // Nothing of the old session is sent or shown in the new one.
      expect(weakness.prepareCalls, hasLength(1));
      expect(find.byType(SnackBar), findsNothing);
      expect(weakness.listCalls, 1);

      await tester.tap(find.text('약점 노트').last);
      await tester.pumpAndSettle();
      expect(weakness.listCalls, 2);
      expect(find.text('B의 질문'), findsOneWidget);
      expect(find.text('이직하려는 이유가 무엇인가요?'), findsNothing);
      // The default segment, not the old session's 전체.
      expect(find.text('1개 중 0개 준비 완료'), findsOneWidget);
      final segments = tester.widget<SegmentedButton<PrepFilter>>(
        find.byType(SegmentedButton<PrepFilter>),
      );
      expect(segments.selected, {PrepFilter.todo});
    });

    testWidgets('logout: login without a notice; the shell starts over', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.text('설정'));
      await tester.pumpAndSettle();
      expect(auth.getAccountCalls, 1);
      expect(find.text('user@example.com'), findsOneWidget);
      await tester.tap(find.text('설정').last);
      await tester.pumpAndSettle();
      expect(auth.getAccountCalls, 2);

      await tester.tap(find.text('로그아웃'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, '로그아웃'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsNothing);
      expect(find.text('user@example.com'), findsNothing);

      await login(tester);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 0);
    });

    testWidgets('account deletion: login with the thank-you SnackBar', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.text('설정'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('회원 탈퇴'));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, '회원 탈퇴'));
      await tester.pumpAndSettle();

      expect(
        find.byType(DeleteAccountScreen, skipOffstage: false),
        findsNothing,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('회원 탈퇴가 완료되었어요. 그동안 이용해 주셔서 감사해요.'), findsOneWidget);
    });

    testWidgets('a session that ends while deleting explains what to do', (
      tester,
    ) async {
      await pumpApp(tester);
      for (final (unconfirmed, body) in [
        (false, '탈퇴하려면 다시 로그인한 뒤 설정에서 진행해 주세요.'),
        (true, '탈퇴가 이미 완료되었을 수 있어요. 다시 로그인되지 않으면 탈퇴된 거예요.'),
      ]) {
        auth.state.value = AuthState.signedOut(
          SignOutReason.deleteNeedsLogin,
          deletionUnconfirmed: unconfirmed,
        );
        await tester.pumpAndSettle();
        expect(find.text(body), findsOneWidget);
      }
    });
  });
}
