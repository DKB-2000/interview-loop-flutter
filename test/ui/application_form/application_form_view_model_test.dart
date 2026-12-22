import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/application.dart';
import 'package:interview_loop/ui/application_form/view_models/application_form_view_model.dart';
import 'package:interview_loop/ui/core/forms/form_view_model.dart';
import 'package:interview_loop/utils/result.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeApplicationRepository repository;
  late ApplicationFormViewModel viewModel;

  ApplicationFormViewModel create({Application? initial}) =>
      ApplicationFormViewModel(
        applicationRepository: repository,
        initial: initial,
      );

  void fillRequired(ApplicationFormViewModel vm) {
    vm
      ..companyName = '  다솜커머스 '
      ..position = '서버 개발자'
      ..source = ApplicationSource.saramin;
  }

  setUp(() {
    repository = FakeApplicationRepository(
      applications: [testApplication(id: 1, memo: '추천')],
    );
    viewModel = create();
  });

  tearDown(() => viewModel.dispose());

  group('create', () {
    test('starts clean with 지원 완료 and save available', () {
      expect(viewModel.isEdit, isFalse);
      expect(viewModel.stageType, StageType.applied);
      expect(viewModel.isDirty, isFalse);
      expect(viewModel.canSave, isTrue);
      expect(viewModel.needsDiscardConfirmation, isFalse);
      // No errors before the first save attempt.
      expect(viewModel.issueFor(ApplicationField.companyName), isNull);
    });

    test('empty save shows required issues and sends nothing', () async {
      await viewModel.save.execute();

      expect(viewModel.save.error, isTrue);
      expect(viewModel.submitError, FormSubmitError.invalidInput);
      expect(
        viewModel.issueFor(ApplicationField.companyName),
        isA<RequiredIssue>(),
      );
      expect(
        viewModel.issueFor(ApplicationField.position),
        isA<RequiredIssue>(),
      );
      expect(viewModel.issueFor(ApplicationField.source), isA<RequiredIssue>());
      expect(viewModel.firstFieldWithIssue, ApplicationField.companyName);
      expect(repository.createCalls, isEmpty);

      // After the first attempt errors update live.
      viewModel.companyName = '다솜커머스';
      expect(viewModel.issueFor(ApplicationField.companyName), isNull);
      expect(viewModel.firstFieldWithIssue, ApplicationField.position);
    });

    test('length limits mirror the server (100 / 2000 / 1000)', () async {
      fillRequired(viewModel);
      viewModel
        ..companyName = 'a' * 101
        ..position = 'p' * 100
        ..memo = 'a' * 1001
        ..stageName = 'b' * 101;

      await viewModel.save.execute();

      expect(
        viewModel.issueFor(ApplicationField.companyName),
        isA<TooLongIssue>().having((i) => i.max, 'max', 100),
      );
      expect(viewModel.issueFor(ApplicationField.position), isNull);
      expect(
        viewModel.issueFor(ApplicationField.memo),
        isA<TooLongIssue>().having((i) => i.max, 'max', 1000),
      );
      expect(
        viewModel.issueFor(ApplicationField.stageName),
        isA<TooLongIssue>().having((i) => i.max, 'max', 100),
      );
      expect(viewModel.issueCount, 3);
    });

    test(
      'link: whitespace rejected, limit counts the added https://',
      () async {
        fillRequired(viewModel);
        viewModel.jobPostingUrl = 'not a link';
        await viewModel.save.execute();
        expect(
          viewModel.issueFor(ApplicationField.jobPostingUrl),
          isA<InvalidFormatIssue>(),
        );

        viewModel.jobPostingUrl = 'a' * 1993; // 8 + 1993 = 2001
        expect(
          viewModel.issueFor(ApplicationField.jobPostingUrl),
          isA<TooLongIssue>().having((i) => i.max, 'max', 2000),
        );
        viewModel.jobPostingUrl = 'a' * 1992;
        expect(viewModel.issueFor(ApplicationField.jobPostingUrl), isNull);
      },
    );

    test('link without a scheme is sent with https://', () async {
      fillRequired(viewModel);
      viewModel.jobPostingUrl = '  www.wanted.co.kr/wd/1 ';

      await viewModel.save.execute();

      expect(
        repository.createCalls.single.input.jobPostingUrl,
        'https://www.wanted.co.kr/wd/1',
      );
    });

    test('valid save creates with stage and marks saved', () async {
      fillRequired(viewModel);
      viewModel
        ..deadline = DateTime(2026, 12, 31, 18, 30)
        ..stageType = StageType.document
        ..stageName = '서류 검토';
      expect(viewModel.isDirty, isTrue);
      expect(viewModel.needsDiscardConfirmation, isTrue);

      await viewModel.save.execute();

      final saved = (viewModel.save.result! as Ok<Application>).value;
      expect(saved.companyName, '다솜커머스');
      expect(saved.result, ApplicationResult.inProgress);
      final call = repository.createCalls.single;
      expect(call.stage.stageType, StageType.document);
      expect(call.stage.stageName, '서류 검토');
      // Time of day is dropped from dates.
      expect(call.input.deadline, DateTime(2026, 12, 31));
      expect(viewModel.saved, isTrue);
      expect(viewModel.needsDiscardConfirmation, isFalse);
    });

    test('server field errors show verbatim and clear on edit', () async {
      fillRequired(viewModel);
      repository.createError = const ValidationException(
        fieldErrors: {
          'companyName': '회사명은 필수입니다.',
          'somethingElse': '알 수 없는 오류',
        },
      );

      await viewModel.save.execute();

      expect(viewModel.submitError, FormSubmitError.invalidInput);
      expect(
        viewModel.issueFor(ApplicationField.companyName),
        isA<ServerIssue>().having((i) => i.message, 'message', '회사명은 필수입니다.'),
      );
      expect(viewModel.unmappedServerMessages, ['알 수 없는 오류']);

      viewModel.companyName = '다솜';
      expect(viewModel.issueFor(ApplicationField.companyName), isNull);
    });

    test(
      '400 without field errors and network errors are form errors',
      () async {
        fillRequired(viewModel);
        repository.createError = const ValidationException();
        await viewModel.save.execute();
        expect(viewModel.submitError, FormSubmitError.failed);

        repository.createError = const NetworkException();
        await viewModel.save.execute();
        expect(viewModel.submitError, FormSubmitError.failed);
        expect(viewModel.saved, isFalse);
      },
    );
  });

  group('edit', () {
    setUp(() {
      viewModel.dispose();
      viewModel = create(initial: repository.applications.single);
    });

    test('prefills, hides stage fields and needs a change to save', () {
      expect(viewModel.isEdit, isTrue);
      expect(viewModel.companyName, '새벽소프트');
      expect(viewModel.memo, '추천');
      expect(viewModel.showsStage, isFalse);
      expect(viewModel.fields, isNot(contains(ApplicationField.stageType)));
      expect(viewModel.isDirty, isFalse);
      expect(viewModel.canSave, isFalse);

      viewModel.memo = '추천 ';
      expect(viewModel.isDirty, isFalse, reason: 'trailing space only');

      viewModel.appliedAt = null;
      expect(viewModel.isDirty, isTrue);
      expect(viewModel.canSave, isTrue);
    });

    test('save sends PUT data for the application', () async {
      viewModel.position = '플랫폼 엔지니어';

      await viewModel.save.execute();

      expect(viewModel.save.completed, isTrue);
      expect(repository.updateCalls.single.id, 1);
      expect(repository.applications.single.position, '플랫폼 엔지니어');
      expect(repository.applications.single.stageName, '1차 실무 면접');
    });

    test('404 reports notFound', () async {
      viewModel.position = 'x';
      repository.updateError = const NotFoundException();

      await viewModel.save.execute();

      expect(viewModel.submitError, FormSubmitError.notFound);
    });
  });
}
