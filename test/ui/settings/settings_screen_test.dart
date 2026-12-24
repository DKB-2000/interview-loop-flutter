import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/ui/settings/view_models/settings_view_model.dart';
import 'package:interview_loop/ui/settings/widgets/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';

void main() {
  late FakeAppInfoRepository appInfo;
  late List<String?> openedLicenses;

  Future<void> pumpScreen(
    WidgetTester tester, {
    ThemeMode themeMode = ThemeMode.light,
    bool settle = true,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    openedLicenses = [];
    final viewModel = SettingsViewModel(appInfoRepository: appInfo);
    addTearDown(viewModel.dispose);
    viewModel.load.execute().ignore();
    await tester.pumpWidget(
      testApp(
        SettingsScreen(
          viewModel: viewModel,
          onOpenLicenses: (version) async => openedLicenses.add(version),
        ),
        themeMode: themeMode,
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }

  setUp(() => appInfo = FakeAppInfoRepository());

  testWidgets('pre-auth build: only the 정보 section (frame 2)', (tester) async {
    await pumpScreen(tester);

    expect(find.widgetWithText(AppBar, '설정'), findsOneWidget);
    expect(find.text('정보'), findsOneWidget);
    expect(find.text('오픈소스 라이선스'), findsOneWidget);
    expect(find.text('앱 버전'), findsOneWidget);
    expect(find.text('0.1.0 (3)'), findsOneWidget);
    // No account section, and no privacy policy until its URL exists.
    for (final text in ['계정', '로그아웃', '회원 탈퇴', '개인정보처리방침']) {
      expect(find.text(text), findsNothing);
    }
  });

  testWidgets('오픈소스 라이선스 opens the licenses page with the version', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('오픈소스 라이선스'));
    await tester.pumpAndSettle();

    expect(openedLicenses, ['0.1.0 (3)']);
  });

  testWidgets('version semantics are merged; the row is not a button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester);

    final node = tester.getSemantics(find.bySemanticsLabel('앱 버전 0.1.0, 빌드 3'));
    expect(node.flagsCollection.isButton, isFalse);
    handle.dispose();
  });

  testWidgets('version loading or unavailable: no value, rows still work', (
    tester,
  ) async {
    appInfo.gate = Completer<void>();
    await pumpScreen(tester, settle: false);
    expect(find.text('0.1.0 (3)'), findsNothing);
    await tester.tap(find.text('오픈소스 라이선스'));
    await tester.pump();
    expect(openedLicenses, [null]);
    appInfo.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('0.1.0 (3)'), findsOneWidget);

    appInfo
      ..gate = null
      ..error = const NetworkException();
    await pumpScreen(tester);
    expect(find.text('앱 버전'), findsOneWidget);
    expect(find.text('0.1.0 (3)'), findsNothing);
  });

  testWidgets('large text moves the version under the title', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(tester);

    final tile = tester.widget<ListTile>(
      find.ancestor(of: find.text('앱 버전'), matching: find.byType(ListTile)),
    );
    expect(tile.trailing, isNull);
    expect(tile.subtitle, isNotNull);
    expect(tester.takeException(), isNull);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('follows a11y guidelines ($mode)', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpScreen(tester, themeMode: mode);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
