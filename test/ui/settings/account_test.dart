import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/auth.dart';
import 'package:interview_loop/ui/settings/view_models/delete_account_view_model.dart';
import 'package:interview_loop/ui/settings/view_models/settings_view_model.dart';
import 'package:interview_loop/ui/settings/widgets/delete_account_screen.dart';
import 'package:interview_loop/ui/settings/widgets/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';

void main() {
  late FakeAuthRepository auth;
  late List<Uri> opened;
  late int deleteOpened;

  void useView(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpSettings(
    WidgetTester tester, {
    Uri? policy,
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    useView(tester);
    final viewModel = SettingsViewModel(
      appInfoRepository: FakeAppInfoRepository(),
      authRepository: auth,
    );
    addTearDown(viewModel.dispose);
    viewModel.load.execute().ignore();
    viewModel.loadAccount.execute().ignore();
    await tester.pumpWidget(
      testApp(
        SettingsScreen(
          viewModel: viewModel,
          onOpenLicenses: (_) async {},
          onDeleteAccount: () => deleteOpened++,
          privacyPolicyUrl: policy,
          openUrl: (uri) async {
            opened.add(uri);
            return true;
          },
        ),
        themeMode: themeMode,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpDelete(
    WidgetTester tester, {
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    useView(tester);
    final viewModel = DeleteAccountViewModel(authRepository: auth);
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      testApp(DeleteAccountScreen(viewModel: viewModel), themeMode: themeMode),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    auth = FakeAuthRepository(initial: const AuthState.signedIn());
    opened = [];
    deleteOpened = 0;
  });

  final deleteButton = find.widgetWithText(FilledButton, '회원 탈퇴');

  group('14 계정', () {
    testWidgets('loads the email; the row is not a button', (tester) async {
      final handle = tester.ensureSemantics();
      auth.gate = Completer();
      await pumpSettings(tester);
      expect(find.text('계정'), findsOneWidget);
      expect(find.bySemanticsLabel('계정 정보를 불러오는 중'), findsOneWidget);
      expect(find.text('로그아웃'), findsOneWidget);

      auth.gate!.complete();
      await tester.pumpAndSettle();
      final node = tester.getSemantics(
        find.bySemanticsLabel('로그인한 계정, user@example.com'),
      );
      expect(node.flagsCollection.isButton, isFalse);
      handle.dispose();
    });

    testWidgets('the saved email shows at once, also when loading fails', (
      tester,
    ) async {
      auth
        ..savedEmail = 'saved@example.com'
        ..getAccountError = const NetworkException();
      await pumpSettings(tester);
      expect(find.text('saved@example.com'), findsOneWidget);
      expect(find.text('계정 정보를 불러오지 못했어요'), findsNothing);
    });

    testWidgets('error: inline with retry; the other rows still work', (
      tester,
    ) async {
      auth.getAccountError = const NetworkException();
      await pumpSettings(tester);
      expect(find.text('계정 정보를 불러오지 못했어요'), findsOneWidget);
      await tester.tap(find.text('회원 탈퇴'));
      expect(deleteOpened, 1);

      auth.getAccountError = null;
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();
      expect(find.text('user@example.com'), findsOneWidget);
    });

    testWidgets('logout asks first', (tester) async {
      await pumpSettings(tester);
      await tester.tap(find.text('로그아웃'));
      await tester.pumpAndSettle();
      expect(find.text('로그아웃할까요?'), findsOneWidget);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect(auth.logoutCalls, 0);

      await tester.tap(find.text('로그아웃'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, '로그아웃'));
      await tester.pumpAndSettle();
      expect(auth.logoutCalls, 1);
    });

    testWidgets('개인정보처리방침 only with a URL', (tester) async {
      await pumpSettings(tester);
      expect(find.text('개인정보처리방침'), findsNothing);

      final policy = Uri.parse('https://example.com/privacy');
      await pumpSettings(tester, policy: policy);
      await tester.tap(find.text('개인정보처리방침'));
      expect(opened, [policy]);
    });
  });

  group('15 회원 탈퇴', () {
    testWidgets('the button needs the checkbox', (tester) async {
      auth.savedEmail = 'user@example.com';
      await pumpDelete(tester);
      expect(
        find.text('user@example.com 계정과 함께 아래 기록이 모두 지워져요.'),
        findsOneWidget,
      );
      await tester.tap(deleteButton);
      await tester.pump();
      expect(auth.deleteCalls, 0);

      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();
      expect(auth.deleteCalls, 1);
    });

    testWidgets('without an email the sentence leaves it out', (tester) async {
      await pumpDelete(tester);
      expect(find.text('계정과 함께 아래 기록이 모두 지워져요.'), findsOneWidget);
    });

    testWidgets('deleting locks the page; a failure keeps the check and '
        'offers retry', (tester) async {
      auth
        ..gate = Completer()
        ..deleteAccountError = const ServerException(statusCode: 500);
      await pumpDelete(tester);
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();
      await tester.tap(deleteButton);
      await tester.pump();
      expect(find.text('탈퇴 처리 중…'), findsOneWidget);
      final back = find.ancestor(
        of: find.byIcon(Icons.arrow_back),
        matching: find.byType(IconButton),
      );
      expect(tester.widget<IconButton>(back).onPressed, isNull);
      expect(
        tester
            .widget<CheckboxListTile>(find.byType(CheckboxListTile))
            .onChanged,
        isNull,
      );
      expect(
        tester.widget<PopScope<void>>(find.byType(PopScope<void>)).canPop,
        isFalse,
      );

      auth.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('탈퇴하지 못했어요. 잠시 후 다시 시도해 주세요.'), findsOneWidget);
      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isTrue,
      );
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();
      expect(auth.deleteCalls, 2);
    });
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('14 and 15 follow a11y guidelines ($mode)', (tester) async {
      final handle = tester.ensureSemantics();
      Future<void> check() async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await pumpSettings(
        tester,
        policy: Uri.parse('https://example.com'),
        themeMode: mode,
      );
      await check();
      await pumpDelete(tester, themeMode: mode);
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await check();
      handle.dispose();
    });
  }

  testWidgets('14 and 15 survive 200 % text and a long email', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    auth.savedEmail = '${'very.long.name' * 6}@example.com';
    await pumpSettings(tester);
    expect(tester.takeException(), isNull);
    await pumpDelete(tester);
    expect(tester.takeException(), isNull);
  });
}
