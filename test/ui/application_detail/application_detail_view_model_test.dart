import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/application.dart';
import 'package:interview_loop/domain/models/application_query.dart';
import 'package:interview_loop/ui/application_detail/view_models/application_detail_view_model.dart';
import 'package:interview_loop/utils/result.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeApplicationRepository applications;
  late FakeInterviewRepository interviews;
  late ApplicationDetailViewModel viewModel;

  ApplicationDetailViewModel create({int id = 1}) => ApplicationDetailViewModel(
    applicationId: id,
    applicationRepository: applications,
    interviewRepository: interviews,
    clock: testClock,
  );

  setUp(() {
    applications = FakeApplicationRepository(
      applications: [testApplication(id: 1)],
    );
    interviews = FakeInterviewRepository(
      interviews: [
        testInterview(id: 1, round: 1, interviewedAt: DateTime(2026, 12, 3)),
        testInterview(id: 2, round: 2, interviewedAt: DateTime(2026, 12, 10)),
      ],
    );
    viewModel = create();
  });

  tearDown(() => viewModel.dispose());

  test('loadAll loads the application and interviews, newest first', () async {
    await viewModel.loadAll();

    expect(viewModel.application?.companyName, '새벽소프트');
    expect(viewModel.interviewsLoaded, isTrue);
    expect(viewModel.interviews.map((i) => i.round), [2, 1]);
    expect(viewModel.outcome, ApplicationDetailOutcome.unchanged);
  });

  test('interview failure does not block the application', () async {
    interviews.error = const NetworkException();

    await viewModel.loadAll();

    expect(viewModel.application, isNotNull);
    expect(viewModel.loadInterviews.error, isTrue);
    expect(viewModel.interviewsLoaded, isFalse);
    expect(viewModel.isNotFound, isFalse);
  });

  test('404 switches to not found and asks the list to refresh', () async {
    viewModel.dispose();
    viewModel = create(id: 42);

    await viewModel.loadAll();

    expect(viewModel.isNotFound, isTrue);
    expect(viewModel.outcome, ApplicationDetailOutcome.changed);
  });

  test('changeResult updates the application and marks changed', () async {
    await viewModel.loadAll();

    await viewModel.changeResult.execute(ApplicationResult.rejected);

    expect(viewModel.changeResult.completed, isTrue);
    expect(viewModel.application?.result, ApplicationResult.rejected);
    expect(viewModel.application?.isStageLocked, isTrue);
    expect(viewModel.outcome, ApplicationDetailOutcome.changed);
  });

  test('a failed changeResult keeps the old state', () async {
    await viewModel.loadAll();
    applications.changeResultError = const NetworkException();

    await viewModel.changeResult.execute(ApplicationResult.passed);

    expect(viewModel.changeResult.error, isTrue);
    expect(viewModel.application?.result, ApplicationResult.inProgress);
    expect(viewModel.outcome, ApplicationDetailOutcome.unchanged);
  });

  test('changeStage updates stage and name', () async {
    await viewModel.loadAll();

    await viewModel.changeStage.execute(
      const StageChange(stageType: StageType.executiveInterview),
    );

    expect(viewModel.application?.stageType, StageType.executiveInterview);
    expect(viewModel.application?.stageName, isNull);
  });

  test('409 on changeStage re-fetches and reports the conflict', () async {
    await viewModel.loadAll();
    applications
      ..changeStageError = const ConflictException()
      ..resultOnConflict = ApplicationResult.withdrawn;

    await viewModel.changeStage.execute(
      const StageChange(stageType: StageType.offer),
    );

    final result = viewModel.changeStage.result;
    expect(result, isA<Error<void>>());
    expect((result! as Error<void>).error, isA<ConflictException>());
    expect(viewModel.application?.result, ApplicationResult.withdrawn);
    expect(viewModel.application?.isStageLocked, isTrue);
    expect(viewModel.application?.stageType, StageType.practicalInterview);
  });

  test('delete reports deleted', () async {
    await viewModel.loadAll();

    await viewModel.delete.execute();

    expect(viewModel.delete.completed, isTrue);
    expect(viewModel.outcome, ApplicationDetailOutcome.deleted);
    expect(applications.applications, isEmpty);
  });

  test('a 404 on delete shows not found', () async {
    await viewModel.loadAll();
    applications.deleteError = const NotFoundException();

    await viewModel.delete.execute();

    expect(viewModel.isNotFound, isTrue);
  });
}
