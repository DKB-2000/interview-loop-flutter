import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/interview.dart';
import 'package:interview_loop/ui/core/forms/form_view_model.dart';
import 'package:interview_loop/ui/interview_form/view_models/interview_form_view_model.dart';
import 'package:interview_loop/utils/result.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeInterviewRepository repository;
  late InterviewFormViewModel viewModel;

  InterviewFormViewModel create({Interview? initial, int round = 3}) =>
      InterviewFormViewModel(
        interviewRepository: repository,
        applicationId: 1,
        initial: initial,
        suggestedRound: round,
      );

  setUp(() {
    repository = FakeInterviewRepository(
      interviews: [
        testInterview(
          id: 5,
          round: 2,
          format: InterviewFormat.onsite,
          interviewedAt: DateTime(2026, 12, 13, 14, 30),
        ),
      ],
    );
    viewModel = create();
  });

  tearDown(() => viewModel.dispose());

  group('create', () {
    test('prefills the suggested round only', () {
      expect(viewModel.roundText, '3');
      expect(viewModel.format, isNull);
      expect(viewModel.date, isNull);
      expect(viewModel.time, isNull);
      expect(viewModel.isDirty, isFalse);
      expect(viewModel.canSave, isTrue);
    });

    test('missing values show required issues in field order', () async {
      await viewModel.save.execute();

      expect(viewModel.submitError, FormSubmitError.invalidInput);
      expect(viewModel.issueFor(InterviewField.round), isNull);
      for (final field in [
        InterviewField.format,
        InterviewField.date,
        InterviewField.time,
      ]) {
        expect(
          viewModel.issueFor(field),
          isA<RequiredIssue>(),
          reason: '$field',
        );
      }
      expect(viewModel.firstFieldWithIssue, InterviewField.format);
      expect(repository.saveCalls, isEmpty);
    });

    test('round must be a number of at least 1', () async {
      viewModel.roundText = '';
      await viewModel.save.execute();
      expect(viewModel.issueFor(InterviewField.round), isA<RequiredIssue>());

      viewModel.roundText = '0';
      expect(
        viewModel.issueFor(InterviewField.round),
        isA<TooSmallIssue>().having((i) => i.min, 'min', 1),
      );
    });

    test('valid save combines date and time and creates', () async {
      viewModel
        ..format = InterviewFormat.video
        ..date = DateTime(2026, 12, 20, 23, 59)
        ..time = (hour: 9, minute: 5)
        ..review = '  화상 연결이 불안정했다  ';

      await viewModel.save.execute();

      final call = repository.saveCalls.single;
      expect(call.applicationId, 1);
      expect(call.interviewId, isNull);
      expect(call.input.round, 3);
      expect(call.input.interviewedAt, DateTime(2026, 12, 20, 9, 5));
      final saved = (viewModel.save.result! as Ok<Interview>).value;
      expect(saved.review, '화상 연결이 불안정했다');
      expect(viewModel.saved, isTrue);
    });

    test('server interviewedAt message shows under the date and clears when '
        'the time changes', () async {
      viewModel
        ..format = InterviewFormat.phone
        ..date = DateTime(2026, 12, 20)
        ..time = (hour: 10, minute: 0);
      repository.createError = const ValidationException(
        fieldErrors: {'interviewedAt': '면접 일시는 필수입니다.'},
      );

      await viewModel.save.execute();

      expect(
        viewModel.issueFor(InterviewField.date),
        isA<ServerIssue>().having((i) => i.message, 'message', '면접 일시는 필수입니다.'),
      );
      expect(viewModel.issueFor(InterviewField.time), isNull);

      viewModel.time = (hour: 11, minute: 0);
      expect(viewModel.issueFor(InterviewField.date), isNull);
    });
  });

  group('edit', () {
    setUp(() {
      viewModel.dispose();
      viewModel = create(initial: repository.interviews.single);
    });

    test('prefills from the interview and needs a change', () {
      expect(viewModel.roundText, '2');
      expect(viewModel.format, InterviewFormat.onsite);
      expect(viewModel.date, DateTime(2026, 12, 13));
      expect(viewModel.time, (hour: 14, minute: 30));
      expect(viewModel.isDirty, isFalse);
      expect(viewModel.canSave, isFalse);

      viewModel.time = (hour: 15, minute: 0);
      expect(viewModel.isDirty, isTrue);
      expect(viewModel.canSave, isTrue);
    });

    test('save updates the interview', () async {
      viewModel.roundText = '3';

      await viewModel.save.execute();

      expect(viewModel.save.completed, isTrue);
      expect(repository.saveCalls.single.interviewId, 5);
      expect(repository.interviews.single.round, 3);
    });
  });
}
