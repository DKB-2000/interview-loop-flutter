import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/application.dart';
import 'package:interview_loop/ui/application_form/view_models/application_form_view_model.dart';
import 'package:interview_loop/ui/application_form/widgets/application_form_screen.dart';
import 'package:interview_loop/ui/core/forms/form_outcome.dart';
import 'package:interview_loop/ui/core/forms/form_widgets.dart';
import 'package:interview_loop/ui/core/localization/formatters.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/app.dart';
import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeApplicationRepository repository;
  late ApplicationFormViewModel viewModel;
  late Future<Object?> popped;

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
              onSaved: (saved) =>
                  Navigator.of(context).pop(FormSaved<Application>(saved)),
            ),
          ),
        );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);
  Finder saveButton() => find.widgetWithText(TextButton, '저장');

  Future<void> fillRequired(WidgetTester tester) async {
    await tester.enterText(field('회사명'), '다솜커머스');
    await tester.enterText(field('포지션'), '서버 개발자');
    await tester.tap(find.widgetWithText(PickerField, '지원 경로'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('원티드'));
    await tester.pumpAndSettle();
  }

  setUp(() {
    repository = FakeApplicationRepository(
      applications: [testApplication(id: 1, memo: '추천으로 지원')],
    );
  });

  testWidgets('create: empty save shows the missing fields', (tester) async {
    await pumpForm(tester);

    expect(find.text('지원 내역 추가'), findsOneWidget);
    expect(find.text('지원 완료'), findsOneWidget); // Default stage.

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('회사명을 입력해 주세요.'), findsOneWidget);
    expect(find.text('포지션을 입력해 주세요.'), findsOneWidget);
    expect(find.text('지원 경로를 선택해 주세요.'), findsOneWidget);
    expect(repository.createCalls, isEmpty);
    // Focus moved to the first invalid field.
    final company = tester.widget<TextField>(field('회사명'));
    expect(company.focusNode?.hasFocus, isTrue);
  });

  testWidgets('create: fill, pick source and a date, clear it, save', (
    tester,
  ) async {
    await pumpForm(tester);
    await fillRequired(tester);
    expect(find.text('원티드'), findsOneWidget);

    await tester.tap(find.widgetWithText(PickerField, '마감일 (선택)'));
    await tester.pumpAndSettle();
    expect(find.text('마감일 선택'), findsOneWidget); // Korean picker.
    await tester.tap(find.text('20').first);
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    final now = DateTime.now();
    expect(find.text(formatDate(DateTime(now.year, now.month, 20))), findsOne);

    await tester.tap(find.byTooltip('마감일 (선택) 지우기'));
    await tester.pumpAndSettle();
    expect(viewModel.deadline, isNull);

    await tester.tap(find.widgetWithText(PickerField, '지원일 (선택)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20').first);
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    final outcome = await popped;
    expect(outcome, isA<FormSaved<Application>>());
    final call = repository.createCalls.single;
    expect(call.input.companyName, '다솜커머스');
    expect(call.input.source, ApplicationSource.wanted);
    expect(call.input.appliedAt, DateTime(now.year, now.month, 20));
    expect(call.input.deadline, isNull);
    expect(call.stage.stageType, StageType.applied);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('server field message is shown as is', (tester) async {
    await pumpForm(tester);
    await fillRequired(tester);
    repository.createError = const ValidationException(
      fieldErrors: {'position': '포지션은 필수입니다.'},
    );

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('포지션은 필수입니다.'), findsOneWidget);
    expect(find.text('지원 내역 추가'), findsOneWidget); // Still open.

    await tester.enterText(field('포지션'), '플랫폼 엔지니어');
    await tester.pumpAndSettle(); // The error text fades out.
    expect(find.text('포지션은 필수입니다.'), findsNothing);
  });

  testWidgets('network failure shows a banner and keeps the input', (
    tester,
  ) async {
    await pumpForm(tester);
    await fillRequired(tester);
    repository.createError = const NetworkException();

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    expect(find.text('저장하지 못했어요. 다시 시도해 주세요.'), findsOneWidget);
    expect(find.text('다솜커머스'), findsOneWidget);
  });

  testWidgets('saving shows progress and blocks input', (tester) async {
    await pumpForm(tester);
    await fillRequired(tester);
    final gate = repository.saveGate = Completer<void>();

    await tester.tap(saveButton());
    await tester.pump();

    expect(find.bySemanticsLabel('저장 중'), findsOneWidget);
    expect(tester.widget<TextField>(field('회사명')).enabled, isFalse);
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

  testWidgets('unsaved changes ask before leaving', (tester) async {
    await pumpForm(tester);
    await tester.enterText(field('회사명'), '다솜커머스');
    await tester.pump();

    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();
    expect(find.text('저장하지 않고 나갈까요?'), findsOneWidget);

    await tester.tap(find.text('계속 작성'));
    await tester.pumpAndSettle();
    expect(find.text('지원 내역 추가'), findsOneWidget);

    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('나가기'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(await popped, isNull);
  });

  testWidgets('without changes closing does not ask', (tester) async {
    await pumpForm(tester);

    await tester.tap(find.byTooltip('닫기'));
    await tester.pumpAndSettle();

    expect(find.text('저장하지 않고 나갈까요?'), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('edit: prefilled, no stage fields, save needs a change', (
    tester,
  ) async {
    await pumpForm(tester, initial: repository.applications.single);

    expect(find.text('지원 내역 수정'), findsOneWidget);
    expect(find.text('새벽소프트'), findsOneWidget);
    expect(find.text('현재 단계'), findsNothing);
    expect(find.text('단계와 결과는 지원 내역 상세 화면에서 바꿀 수 있어요.'), findsOneWidget);
    expect(tester.widget<TextButton>(saveButton()).onPressed, isNull);

    await tester.enterText(field('포지션'), '플랫폼 엔지니어');
    await tester.pump();
    expect(tester.widget<TextButton>(saveButton()).onPressed, isNotNull);

    await tester.tap(saveButton());
    await tester.pumpAndSettle();

    final outcome = await popped as FormSaved<Application>;
    expect(outcome.value.position, '플랫폼 엔지니어');
    expect(repository.updateCalls.single.id, 1);
  });

  testWidgets('edit: 404 closes with target missing', (tester) async {
    await pumpForm(tester, initial: repository.applications.single);
    repository.updateError = const NotFoundException();

    await tester.enterText(field('포지션'), '플랫폼 엔지니어');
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
      find.text('메모 (선택)'),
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
          initial: edit ? repository.applications.single : null,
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
