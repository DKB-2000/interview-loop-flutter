import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/ui/interview_detail/view_models/interview_detail_view_model.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeApplicationRepository applications;
  late FakeInterviewRepository interviews;
  late FakeQuestionRepository questions;

  InterviewDetailViewModel create({String? companyName = '새벽소프트'}) {
    final viewModel = InterviewDetailViewModel(
      applicationId: 1,
      interviewId: 5,
      interviewRepository: interviews,
      questionRepository: questions,
      applicationRepository: applications,
      companyName: companyName,
      position: companyName == null ? null : '백엔드 개발자',
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  setUp(() {
    applications = FakeApplicationRepository(
      applications: [testApplication(id: 1, companyName: '다솜커머스')],
    );
    interviews = FakeInterviewRepository(
      interviews: [testInterview(id: 5, round: 2)],
    );
    questions = FakeQuestionRepository(
      questions: [
        testQuestion(id: 2, interviewId: 5),
        testQuestion(id: 1, interviewId: 5, rating: 4),
        testQuestion(id: 3, interviewId: 9),
      ],
    );
  });

  test('loads interview and questions in API order', () async {
    final viewModel = create();

    await viewModel.loadAll();

    expect(viewModel.interview?.round, 2);
    expect(viewModel.questions.map((q) => q.id), [1, 2]);
    expect(viewModel.outcome, InterviewDetailOutcome.unchanged);
    expect(viewModel.questionContext?.companyName, '새벽소프트');
  });

  test('fetches the company when it was not passed in', () async {
    final viewModel = create(companyName: null);

    await viewModel.loadAll();

    expect(viewModel.companyName, '다솜커머스');
    expect(viewModel.position, '백엔드 개발자 (Java/Spring)');
  });

  test('404 marks not found; questions error is independent', () async {
    interviews = FakeInterviewRepository();
    questions.listError = const NetworkException();
    final viewModel = create();

    await viewModel.loadAll();

    expect(viewModel.isNotFound, isTrue);
    expect(viewModel.loadQuestions.error, isTrue);
    expect(viewModel.outcome, InterviewDetailOutcome.changed);
  });

  test('adding a question appends it and marks changed', () async {
    final viewModel = create();
    await viewModel.loadAll();

    viewModel.addQuestion(testQuestion(id: 10, interviewId: 5));

    expect(viewModel.questions.last.id, 10);
    expect(viewModel.outcome, InterviewDetailOutcome.changed);
  });

  test('delete: success and 404 both count as deleted', () async {
    final viewModel = create();
    await viewModel.loadAll();

    interviews.deleteError = const NetworkException();
    await viewModel.delete.execute();
    expect(viewModel.delete.error, isTrue);
    expect(viewModel.outcome, InterviewDetailOutcome.unchanged);

    interviews.deleteError = const NotFoundException();
    await viewModel.delete.execute();
    expect(viewModel.delete.completed, isTrue);
    expect(viewModel.outcome, InterviewDetailOutcome.deleted);
  });
}
