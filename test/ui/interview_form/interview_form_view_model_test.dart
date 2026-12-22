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

  final today = DateTime(2026, 12, 21, 9, 40);

  /// 새벽소프트's interviews (decisions.md #62): 1차 12.09, 2차 12.14.
  List<Interview> existing() => [
    testInterview(id: 4, round: 1, interviewedAt: DateTime(2026, 12, 9, 14)),
    testInterview(
      id: 5,
      round: 2,
      format: InterviewFormat.onsite,
      interviewedAt: DateTime(2026, 12, 14, 10, 30),
    ),
  ];

  InterviewFormViewModel create({
    Interview? initial,
    List<Interview>? existingInterviews,
  }) => InterviewFormViewModel(
    interviewRepository: repository,
    applicationId: 1,
    initial: initial,
    existingInterviews: existingInterviews,
    clock: () => today,
  );

  setUp(() {
    repository = FakeInterviewRepository(interviews: existing());
    viewModel = create(existingInterviews: existing());
  });

  tearDown(() => viewModel.dispose());

  group('create', () {
    test('defaults: max round + 1, today, no format, no time', () {
      expect(viewModel.roundText, '3');
      expect(viewModel.suggestedFrom?.id, 5);
      expect(viewModel.format, isNull);
      expect(viewModel.date, DateTime(2026, 12, 21));
      expect(viewModel.time, isNull);
      expect(viewModel.sameRoundMatch, isNull);
      // Defaults are initial values (decisions.md #61).
      expect(viewModel.isDirty, isFalse);
      expect(viewModel.canSave, isTrue);
    });

    test('suggestion uses max, not count (a skipped round)', () {
      viewModel.dispose();
      viewModel = create(
        existingInterviews: [
          testInterview(id: 7, round: 3, interviewedAt: DateTime(2026, 12, 1)),
        ],
      );

      expect(viewModel.roundText, '4');
    });

    test('no interviews → 1 without helper; list unavailable → empty', () {
      viewModel.dispose();
      viewModel = create(existingInterviews: const []);
      expect(viewModel.roundText, '1');
      expect(viewModel.suggestedFrom, isNull);

      viewModel.dispose();
      viewModel = create();
      expect(viewModel.roundText, '');
      expect(viewModel.suggestedFrom, isNull);
      expect(viewModel.isDirty, isFalse);
    });

    test('stepper clamps to 1–99; empty + "+" → 1', () {
      viewModel.roundText = '';
      expect(viewModel.canDecrementRound, isFalse);
      viewModel.incrementRound();
      expect(viewModel.roundText, '1');
      expect(viewModel.canDecrementRound, isFalse);

      viewModel.roundText = '99';
      expect(viewModel.canIncrementRound, isFalse);
      viewModel.decrementRound();
      expect(viewModel.roundText, '98');
    });

    test(
      'same round → notice with the most recent match, never an error',
      () async {
        viewModel.decrementRound();

        expect(viewModel.roundText, '2');
        expect(viewModel.sameRoundMatch?.id, 5);
        viewModel
          ..format = InterviewFormat.video
          ..time = (hour: 14, minute: 0);
        await viewModel.save.execute();
        expect(viewModel.save.completed, isTrue);
        expect(repository.saveCalls.single.input.round, 2);
      },
    );

    test('date and time count as one item in the SnackBar count', () async {
      viewModel.date = null;
      await viewModel.save.execute();

      // format + 일시 (date and time together).
      expect(viewModel.issueCount, 2);
    });

    test('missing values show required issues in field order', () async {
      viewModel.date = null;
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
      viewModel = create(initial: repository.interviews.last);
    });

    test('prefills from the interview and needs a change', () {
      expect(viewModel.roundText, '2');
      expect(viewModel.suggestedFrom, isNull);
      expect(viewModel.format, InterviewFormat.onsite);
      expect(viewModel.date, DateTime(2026, 12, 14));
      expect(viewModel.time, (hour: 10, minute: 30));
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
      expect(repository.interviews.last.round, 3);
    });

    test(
      'loads the list in the background; the own record never matches',
      () async {
        await viewModel.loadExistingInterviews.execute();
        expect(viewModel.sameRoundMatch, isNull);

        viewModel.roundText = '1';
        expect(viewModel.sameRoundMatch?.id, 4);
      },
    );

    test('a failed list load is silent', () async {
      repository.error = const NetworkException();

      await viewModel.loadExistingInterviews.execute();

      viewModel.roundText = '1';
      expect(viewModel.sameRoundMatch, isNull);
      expect(viewModel.submitError, isNull);
    });
  });
}
