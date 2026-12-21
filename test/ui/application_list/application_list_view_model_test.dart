import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/application.dart';
import 'package:interview_loop/domain/models/application_query.dart';
import 'package:interview_loop/ui/application_list/view_models/application_list_view_model.dart';
import 'package:interview_loop/utils/result.dart';

import '../../testing/fakes.dart';
import '../../testing/models.dart';

void main() {
  late FakeApplicationRepository repository;
  late ApplicationListViewModel viewModel;

  List<Application> many(int count) => [
    for (var i = 1; i <= count; i++)
      testApplication(id: i, companyName: '회사 $i'),
  ];

  setUp(() {
    repository = FakeApplicationRepository(
      applications: [
        testApplication(id: 1),
        testApplication(
          id: 2,
          companyName: '파랑물류테크',
          result: ApplicationResult.rejected,
        ),
        testApplication(id: 3, companyName: '다솜커머스'),
      ],
    );
    viewModel = ApplicationListViewModel(
      applicationRepository: repository,
      clock: testClock,
    );
  });

  tearDown(() => viewModel.dispose());

  test('starts in the loading state', () {
    expect(viewModel.status, ListLoadStatus.loading);
    expect(viewModel.items, isEmpty);
  });

  test('load requests page 0 and exposes the page', () async {
    await viewModel.load();

    expect(viewModel.status, ListLoadStatus.success);
    expect(viewModel.items.map((a) => a.id), [1, 2, 3]);
    expect(viewModel.totalElements, 3);
    expect(viewModel.hasNext, isFalse);
    expect(repository.listCalls.single.page, 0);
    expect(repository.listCalls.single.filter, const ApplicationFilter());
  });

  test('network failure shows the error state, not invalid filter', () async {
    repository.listError = const NetworkException();

    await viewModel.load();

    expect(viewModel.status, ListLoadStatus.failure);
    expect(viewModel.failure, isA<NetworkException>());
    expect(viewModel.isInvalidFilter, isFalse);
  });

  test('a 400 marks the filter as invalid', () async {
    repository.listError = const ValidationException();

    await viewModel.load();

    expect(viewModel.isInvalidFilter, isTrue);
  });

  test('loadMore appends the next page and stops at the end', () async {
    repository = FakeApplicationRepository(applications: many(5), pageSize: 2);
    viewModel = ApplicationListViewModel(applicationRepository: repository);

    await viewModel.load();
    expect(viewModel.items, hasLength(2));
    expect(viewModel.hasNext, isTrue);

    await viewModel.loadMore();
    await viewModel.loadMore();
    expect(viewModel.items.map((a) => a.id), [1, 2, 3, 4, 5]);
    expect(viewModel.hasNext, isFalse);

    await viewModel.loadMore(); // No next page: no request.
    expect(repository.listCalls.map((c) => c.page), [0, 1, 2]);
  });

  test('a failed next page keeps items and retries the same page', () async {
    repository = FakeApplicationRepository(applications: many(4), pageSize: 2);
    viewModel = ApplicationListViewModel(applicationRepository: repository);
    await viewModel.load();

    repository.listError = const NetworkException();
    await viewModel.loadMore();
    expect(viewModel.loadMoreFailed, isTrue);
    expect(viewModel.items, hasLength(2));
    expect(viewModel.status, ListLoadStatus.success);

    repository.listError = null;
    await viewModel.loadMore();
    expect(viewModel.loadMoreFailed, isFalse);
    expect(viewModel.items, hasLength(4));
    expect(repository.listCalls.map((c) => c.page), [0, 1, 1]);
  });

  test('selecting a filter reloads from page 0 with that filter', () async {
    await viewModel.load();

    await viewModel.selectResult(ApplicationResult.rejected);

    expect(viewModel.filter.result, ApplicationResult.rejected);
    expect(viewModel.items.map((a) => a.id), [2]);
    expect(repository.listCalls.last.page, 0);
    expect(
      repository.listCalls.last.filter,
      const ApplicationFilter(result: ApplicationResult.rejected),
    );
  });

  test('selecting the same filter again does not reload', () async {
    await viewModel.load();
    await viewModel.selectSort(ApplicationSort.createdAtDesc);
    expect(repository.listCalls, hasLength(1));
  });

  test('resetFilters restores defaults', () async {
    await viewModel.selectStage(StageType.offer);
    await viewModel.selectSort(ApplicationSort.companyNameAsc);
    expect(viewModel.filter.isDefault, isFalse);

    await viewModel.resetFilters();

    expect(viewModel.filter.isDefault, isTrue);
    expect(viewModel.items, hasLength(3));
  });

  test('a stale response from an older filter is ignored', () async {
    final slow = Completer<Result<PagedList<Application>>>();
    repository.listHandler = (filter, page) {
      if (filter.result == null) return slow.future;
      return Future.value(
        Result.ok(
          PagedList(
            items: [testApplication(id: 9, result: ApplicationResult.passed)],
            page: 0,
            totalElements: 1,
            hasNext: false,
          ),
        ),
      );
    };

    final first = viewModel.load();
    await viewModel.selectResult(ApplicationResult.passed);
    slow.complete(
      Result.ok(
        PagedList(
          items: [testApplication(id: 1)],
          page: 0,
          totalElements: 1,
          hasNext: false,
        ),
      ),
    );
    await first;

    expect(viewModel.items.map((a) => a.id), [9]);
  });

  test('refresh keeps showing content while it reloads', () async {
    await viewModel.load();
    final gate = Completer<Result<PagedList<Application>>>();
    repository.listHandler = (_, _) => gate.future;

    final refreshing = viewModel.refresh();
    expect(viewModel.status, ListLoadStatus.success);
    expect(viewModel.items, hasLength(3));

    gate.complete(
      const Result.ok(
        PagedList(items: [], page: 0, totalElements: 0, hasNext: false),
      ),
    );
    await refreshing;
    expect(viewModel.items, isEmpty);
  });
}
