import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/application.dart';
import 'package:interview_loop/ui/application_form/view_models/application_form_view_model.dart';
import 'package:interview_loop/ui/application_form/widgets/application_form_screen.dart';
import 'package:interview_loop/ui/core/forms/form_outcome.dart';
import 'package:interview_loop/ui/core/forms/form_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeApplicationRepository repository;
  late ApplicationFormViewModel viewModel;
  late Future<Object?> popped;

  /// Batch 4 sample "today" (decisions.md #62): Monday 2026-12-21.
  DateTime today() => DateTime(2026, 12, 21, 9);

  Future<void> pumpForm(
    WidgetTester tester, {
    Application? initial,
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    viewModel = ApplicationFormViewModel(
      applicationRepository: repository,
      initial: initial,
    );
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      testApp(const Scaffold(body: Text('home')), themeMode: themeMode),
    );
    popped = tester
        .state<NavigatorState>(find.byType(Navigator))
        .push<Object?>(
          MaterialPageRoute<Object?>(
            fullscreenDialog: true,
            builder: (context) => ApplicationFormScreen(
              viewModel: viewModel,
              clock: today,
              onSaved: (saved) =>
                  Navigator.of(context).pop(FormSaved<Application>(saved)),
            ),
          ),
        );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);
  Finder saveButton() => find.widgetWithText(TextButton, '저장');

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fillRequired(WidgetTester tester) async {
    await tester.enterText(field('회사명 *'), '이음헬스케어');
    await tester.enterText(field('포지션 *'), '서버 개발자 (의료 데이터 플랫폼)');
    await tapVisible(tester, find.widgetWithText(ChoiceChip, '잡코리아'));
  }

  setUp(() {
    repository = FakeApplicationRepository(
      applications: [
        testApplication(id: 1, memo: '추천으로 지원'),
        testApplication(
          id: 2,
          companyName: '다솜커머스',
          source: ApplicationSource.jobkorea,
          stageType: StageType.executiveInterview,
          stageName: null,
          result: ApplicationResult.rejected,
        ),
      ],
    );
  });

  testWidgets('create: layout, default stage and info line', (tester) async {
    await pumpForm(tester);

    expect(find.widgetWithText(AppBar, '지원 내역 추가'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.text('지원 경로 *'), findsOneWidget);
    expect(find.text('선택 안 함'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(7));
    expect(
      tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .where((c) => c.selected),
      isEmpty,
    );
    expect(find.widgetWithText(PickerField, '현재 단계 *'), findsOneWidget);
    expect(find.text('지원 완료'), findsOneWidget);
    expect(
      find.text('결과는 ‘진행 중’으로 시작해요. 합격·불합격은 저장한 뒤 상세 화면에서 바꿀 수 있어요.'),
      findsOneWidget,
    );
    expect(find.text('0 / 100'), findsOneWidget); // 단계 상세 이름
    expect(find.text('날짜 선택'), findsNWidgets(2));
    // Company name is autofocused in create mode.
    expect(
      tester.widget<TextField>(field('회사명 *')).focusNode?.hasFocus,
      isTrue,
    );
  });

  testWidgets('create: empty save shows server copy, count and focus', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('확인이 필요한 항목이 3개 있어요.'), findsOneWidget);
    expect(find.text('회사명은 필수입니다.'), findsOneWidget);
    expect(find.text('포지션은 필수입니다.'), findsOneWidget);
    expect(find.text('지원 경로는 필수입니다.'), findsOneWidget);
    expect(repository.createCalls, isEmpty);
    final company = tester.widget<TextField>(field('회사명 *'));
    expect(company.focusNode?.hasFocus, isTrue);
  });

  testWidgets('create: too long values use the server messages', (
    tester,
  ) async {
    await pumpForm(tester);
    await fillRequired(tester);
    await tester.enterText(field('회사명 *'), '가' * 101);
    await tester.enterText(field('공고 링크'), 'example.com/a b');
    await tester.pump();

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('회사명은 100자 이하로 입력하세요'), findsOneWidget);
    expect(find.text('링크에 공백이 있어요. 주소를 다시 확인해 주세요.'), findsOneWidget);
    expect(find.text('확인이 필요한 항목이 2개 있어요.'), findsOneWidget);
  });

  testWidgets('create: stage sheet with 닫기, tap selects and closes', (
    tester,
  ) async {
    await pumpForm(tester);

    await tapVisible(tester, find.widgetWithText(PickerField, '현재 단계 *'));
    expect(find.byType(RadioListTile<int>), findsNWidgets(10));
    expect(find.widgetWithText(TextButton, '닫기'), findsOneWidget);

    await tester.tap(find.text('서류 전형'));
    await tester.pumpAndSettle();

    expect(find.byType(RadioListTile<int>), findsNothing);
    expect(viewModel.stageType, StageType.document);
    expect(viewModel.isDirty, isTrue);
  });

  testWidgets('create: dates with clear, link normalized, replaced by 05', (
    tester,
  ) async {
    await pumpForm(tester);
    await fillRequired(tester);

    await tapVisible(tester, find.widgetWithText(PickerField, '마감일'));
    expect(find.text('마감일 선택'), findsOneWidget); // Korean picker.
    await tester.tap(find.text('31'));
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.text('2026.12.31 (목)'), findsOneWidget);

    await tester.tap(find.byTooltip('마감일 지우기'));
    await tester.pumpAndSettle();
    expect(viewModel.deadline, isNull);

    await tapVisible(tester, find.widgetWithText(PickerField, '지원일'));
    await tester.tap(find.text('확인')); // Opens on today.
    await tester.pumpAndSettle();
    expect(find.text('2026.12.21 (월)'), findsOneWidget);

    await tester.enterText(field('공고 링크'), 'www.example.com/jobs/7');
    await tester.pump();
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(await popped, isA<FormSaved<Application>>());
    final call = repository.createCalls.single;
    expect(call.input.companyName, '이음헬스케어');
    expect(call.input.source, ApplicationSource.jobkorea);
    expect(call.input.appliedAt, DateTime(2026, 12, 21));
    expect(call.input.deadline, isNull);
    expect(call.input.jobPostingUrl, 'https://www.example.com/jobs/7');
    expect(call.stage.stageType, StageType.applied);
  });

  testWidgets('server field message is shown on the field', (tester) async {
    await pumpForm(tester);
    await fillRequired(tester);
    repository.createError = const ValidationException(
      fieldErrors: {'position': '포지션은 100자 이하로 입력하세요'},
    );

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('포지션은 100자 이하로 입력하세요'), findsOneWidget);
    expect(find.text('확인이 필요한 항목이 1개 있어요.'), findsOneWidget);

    await tester.enterText(field('포지션 *'), '플랫폼 엔지니어');
    await tester.pumpAndSettle(); // The error text fades out.
    expect(find.text('포지션은 100자 이하로 입력하세요'), findsNothing);
  });

  testWidgets('network failure: SnackBar with retry, input kept', (
    tester,
  ) async {
    await pumpForm(tester);
    await fillRequired(tester);
    repository.createError = const NetworkException();

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('저장하지 못했어요'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, '다시 시도'), findsOneWidget);
    expect(find.text('이음헬스케어'), findsOneWidget);
  });

  testWidgets('saving shows progress and blocks input', (tester) async {
    await pumpForm(tester);
    await fillRequired(tester);
    final gate = repository.saveGate = Completer<void>();

    await tester.tap(saveButton());
    await tester.pump();

    expect(find.bySemanticsLabel('저장 중'), findsOneWidget);
    expect(tester.widget<TextField>(field('회사명 *')).enabled, isFalse);
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.close))
          .onPressed,
      isNull,
    );

    gate.complete();
    await tester.pumpAndSettle();
    expect(await popped, isA<FormSaved<Application>>());
  });

  testWidgets('unsaved changes ask with the create copy', (tester) async {
    await pumpForm(tester);
    await tester.enterText(field('회사명 *'), '이음헬스케어');
    await tester.pump();

    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();
    expect(find.text('작성한 내용을 버릴까요?'), findsOneWidget);

    await tester.tap(find.text('계속 작성'));
    await tester.pumpAndSettle();
    expect(find.text('지원 내역 추가'), findsOneWidget);

    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('버리기'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(await popped, isNull);
  });

  testWidgets('without changes closing does not ask', (tester) async {
    await pumpForm(tester);

    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();

    expect(find.text('작성한 내용을 버릴까요?'), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('edit, in progress: read-only stage box, PUT on change', (
    tester,
  ) async {
    await pumpForm(tester, initial: repository.applications.first);

    expect(find.widgetWithText(AppBar, '지원 내역 수정'), findsOneWidget);
    expect(find.text('새벽소프트'), findsOneWidget);
    expect(find.widgetWithText(PickerField, '현재 단계 *'), findsNothing);
    expect(find.text('현재 단계'), findsOneWidget);
    expect(find.text('실무 면접'), findsOneWidget);
    expect(find.text('1차 실무 면접'), findsOneWidget);
    expect(find.text('단계는 지원 내역 화면의 ‘단계 변경’에서 바꿀 수 있어요.'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '원티드'))
          .selected,
      isTrue,
    );
    expect(tester.widget<TextButton>(saveButton()).onPressed, isNull);

    await tester.enterText(field('포지션 *'), '플랫폼 엔지니어');
    await tester.pump();
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    final outcome = await popped as FormSaved<Application>;
    expect(outcome.value.position, '플랫폼 엔지니어');
    expect(repository.updateCalls.single.id, 1);
  });

  testWidgets('edit, final result: lock note, other fields editable', (
    tester,
  ) async {
    await pumpForm(tester, initial: repository.applications.last);

    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(
      find.text(
        '결과가 ‘불합격’(으)로 확정되어 단계는 바꿀 수 없어요. 결과를 ‘진행 중’으로 되돌리면 지원 내역 화면에서 다시 바꿀 수 있어요.',
      ),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(field('회사명 *')).enabled, isTrue);
  });

  testWidgets('edit: changed values ask with the edit copy', (tester) async {
    await pumpForm(tester, initial: repository.applications.first);
    await tester.enterText(field('포지션 *'), '플랫폼 엔지니어');
    await tester.pump();

    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();

    expect(find.text('수정한 내용을 버릴까요?'), findsOneWidget);
    expect(find.text('계속 수정'), findsOneWidget);
  });

  testWidgets('edit: 404 closes with target missing', (tester) async {
    await pumpForm(tester, initial: repository.applications.first);
    repository.updateError = const NotFoundException();

    await tester.enterText(field('포지션 *'), '플랫폼 엔지니어');
    await tester.pump();
    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(await popped, isA<FormTargetMissing<Application>>());
  });

  testWidgets('survives 200 % text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpForm(tester);

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      field('메모'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final edit in [false, true]) {
      testWidgets('follows a11y guidelines (edit: $edit, $mode)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpForm(
          tester,
          initial: edit ? repository.applications.last : null,
          themeMode: mode,
        );
        if (!edit) {
          // Include the error state.
          await tester.tap(saveButton());
          await tester.pumpAndSettle();
        }

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  }
}
