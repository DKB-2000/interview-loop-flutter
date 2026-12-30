import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/l10n/app_localizations.dart';
import 'package:interview_loop/ui/settings/server_model_notices.dart';
import 'package:interview_loop/ui/settings/widgets/licenses_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';

void main() {
  late List<Uri> opened;
  late bool openResult;

  Future<void> pumpScreen(
    WidgetTester tester, {
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    opened = [];
    await tester.pumpWidget(
      testApp(
        LicensesScreen(
          appVersion: '0.1.0 (3)',
          openUrl: (uri) async {
            opened.add(uri);
            return openResult;
          },
        ),
        themeMode: themeMode,
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() => openResult = true);

  testWidgets('credits the server-side models (frame 9)', (tester) async {
    await pumpScreen(tester);

    expect(find.widgetWithText(AppBar, '오픈소스 라이선스'), findsOneWidget);
    expect(find.text('서버에서 사용하는 모델'), findsOneWidget);
    expect(
      find.text('비슷한 질문 후보를 찾을 때 서버에서 사용해요. 앱에는 포함되어 있지 않아요.'),
      findsOneWidget,
    );
    expect(find.byType(ServerModelCard), findsNWidgets(3));
    expect(find.text('jhgan/ko-sroberta-multitask'), findsOneWidget);
    expect(find.text('jhgan'), findsOneWidget);
    expect(find.text('CC BY-SA 4.0'), findsNWidgets(3));
    expect(find.text('제작자가 배포한 int8 ONNX 버전을 수정 없이 사용'), findsOneWidget);
    expect(find.text('klue/roberta-base'), findsOneWidget);
    expect(find.text('KLUE Benchmark (Park 외, 2021)'), findsOneWidget);
    expect(find.text('ko-sroberta-multitask의 기반 모델'), findsOneWidget);
    expect(find.text('KorNLI · KorSTS'), findsOneWidget);
    expect(find.text('Kakao Brain'), findsOneWidget);
    expect(
      find.text('서버 모델(ko-sroberta-multitask)을 학습시키는 데 사용한 데이터셋'),
      findsOneWidget,
    );
    expect(find.text('Ham et al., 2020 (arXiv:2004.03289)'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('앱에 포함된 오픈소스'), 200);
    expect(find.text('앱에 포함된 오픈소스'), findsOneWidget);
    expect(
      find.text('Flutter 패키지, Pretendard 글꼴, Material Icons'),
      findsOneWidget,
    );
  });

  testWidgets('links open externally', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('모델 페이지 보기').first);
    await tester.tap(find.text('모델 페이지 보기').last);
    await tester.scrollUntilVisible(find.text('CC BY-SA 4.0 라이선스 전문'), 200);
    await tester.tap(find.text('데이터셋 페이지 보기'));
    await tester.tap(find.text('CC BY-SA 4.0 라이선스 전문'));
    await tester.pumpAndSettle();

    expect(opened.map((u) => '$u'), [
      'https://huggingface.co/jhgan/ko-sroberta-multitask',
      'https://huggingface.co/klue/roberta-base',
      'https://github.com/kakaobrain/kor-nlu-datasets',
      'https://creativecommons.org/licenses/by-sa/4.0/deed.ko',
    ]);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a link that fails shows a SnackBar', (tester) async {
    openResult = false;
    await pumpScreen(tester);
    await tester.scrollUntilVisible(find.text('CC BY-SA 4.0 라이선스 전문'), 200);

    await tester.tap(find.text('CC BY-SA 4.0 라이선스 전문'));
    await tester.pumpAndSettle();

    expect(find.text('링크를 열지 못했어요'), findsOneWidget);
  });

  testWidgets('link semantics name the model and the external browser', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester);

    final node = tester.getSemantics(
      find.bySemanticsLabel('jhgan/ko-sroberta-multitask 모델 페이지 보기'),
    );
    expect(node.hint, '외부 브라우저에서 열려요');
    expect(node.flagsCollection.isLink, isTrue);
    expect(
      find.bySemanticsLabel('KorNLI · KorSTS 데이터셋 페이지 보기'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('앱에 포함된 오픈소스 opens Flutter\'s license page', (tester) async {
    await pumpScreen(tester);

    await tester.scrollUntilVisible(find.text('앱에 포함된 오픈소스'), 200);
    await tester.tap(find.text('앱에 포함된 오픈소스'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final page = tester.widget<LicensePage>(find.byType(LicensePage));
    expect(page.applicationName, 'interview-loop');
    expect(page.applicationVersion, '0.1.0 (3)');
  });

  testWidgets('survives 200 % text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(tester);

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

  test('LicenseRegistry entries carry the same attribution', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('ko'));
    final entries = serverModelLicenseEntries(l10n).toList();

    expect(entries.map((e) => e.packages.single), [
      'jhgan/ko-sroberta-multitask',
      'klue/roberta-base',
      'KorNLI · KorSTS',
    ]);
    final text = entries.first.paragraphs.map((p) => p.text).join('\n');
    expect(text, contains('만든 이: jhgan'));
    expect(text, contains('라이선스: CC BY-SA 4.0'));
    expect(text, contains('변경 사항: 제작자가 배포한 int8 ONNX 버전을 수정 없이 사용'));
    expect(
      text,
      contains('출처: https://huggingface.co/jhgan/ko-sroberta-multitask'),
    );
    expect(
      text,
      contains('https://creativecommons.org/licenses/by-sa/4.0/deed.ko'),
    );
    expect(text, contains('비슷한 질문 후보를 찾을 때 서버에서 사용해요'));
    expect(entries, everyElement(isA<LicenseEntry>()));

    final dataset = entries.last.paragraphs.map((p) => p.text).join('\n');
    expect(dataset, contains('만든 이: Kakao Brain'));
    expect(dataset, contains('라이선스: CC BY-SA 4.0'));
    expect(dataset, contains('학습시키는 데 사용한 데이터셋'));
    // The server uses the model, not the dataset.
    expect(dataset, isNot(contains('서버에서 사용해요')));
    expect(
      dataset,
      contains('출처: https://github.com/kakaobrain/kor-nlu-datasets'),
    );
    expect(
      dataset,
      contains(
        '인용: Ham, J., Choe, Y. J., Park, K., Choi, I., & Soh, H. (2020).',
      ),
    );
    expect(dataset, contains('arXiv:2004.03289'));
    // Models carry no citation paragraph.
    expect(text, isNot(contains('인용:')));
  });
}
