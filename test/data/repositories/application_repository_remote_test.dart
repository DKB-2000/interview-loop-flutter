import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:interview_loop/data/repositories/application/application_repository_remote.dart';
import 'package:interview_loop/data/repositories/interview/interview_repository_remote.dart';
import 'package:interview_loop/data/services/api/api_client.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/application.dart';
import 'package:interview_loop/domain/models/application_input.dart';
import 'package:interview_loop/domain/models/application_query.dart';
import 'package:interview_loop/domain/models/interview.dart';
import 'package:interview_loop/utils/result.dart';

const _baseUrl = 'http://10.0.2.2:8080';

Map<String, Object?> _applicationJson({
  int id = 7,
  String result = 'IN_PROGRESS',
  String? jobPostingUrl = 'https://example.com/jobs/7',
  String? stageName = '1차 실무 면접',
  String? memo = '   ',
}) => {
  'id': id,
  'companyName': '새벽소프트',
  'position': '백엔드 개발자',
  'source': 'JASOSEOL',
  'jobPostingUrl': jobPostingUrl,
  'deadline': '2026-12-31',
  'appliedAt': null,
  'stageType': 'PRACTICAL_INTERVIEW',
  'stageName': stageName,
  'result': result,
  'memo': memo,
  'createdAt': '2026-12-02T10:00:00',
  'updatedAt': '2026-12-10T18:30:00',
};

http.Response _json(Object? body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

http.Response _problem(int status, {Map<String, String>? errors}) => _json({
  'type': 'about:blank',
  'title': 'Error',
  'status': status,
  'detail': '서버 상세 메시지',
  'errors': ?errors,
}, status);

void main() {
  late List<http.Request> requests;

  ApplicationRepositoryRemote repositoryWith(
    Future<http.Response> Function(http.Request request) handler,
  ) {
    requests = [];
    final client = MockClient((request) {
      requests.add(request);
      return handler(request);
    });
    return ApplicationRepositoryRemote(
      apiClient: ApiClient(baseUrl: _baseUrl, httpClient: client),
    );
  }

  group('getApplications', () {
    test('sends paging, sort and only the set filters', () async {
      final repository = repositoryWith(
        (_) async => _json({
          'content': [_applicationJson()],
          'page': 1,
          'size': 20,
          'totalElements': 21,
          'totalPages': 2,
          'hasNext': false,
        }),
      );

      final result = await repository.getApplications(
        filter: const ApplicationFilter(
          result: ApplicationResult.inProgress,
          sort: ApplicationSort.deadlineAsc,
        ),
        page: 1,
      );

      final uri = requests.single.url;
      expect(uri.path, '/applications');
      expect(uri.queryParameters, {
        'result': 'IN_PROGRESS',
        'page': '1',
        'size': '20',
        'sort': 'deadline,asc',
      });
      final page = (result as Ok<PagedList<Application>>).value;
      expect(page.page, 1);
      expect(page.totalElements, 21);
      expect(page.hasNext, isFalse);
      expect(page.items.single.id, 7);
    });

    test('maps JSON fields, enums, dates and blank strings', () async {
      final repository = repositoryWith(
        (_) async => _json({
          'content': [_applicationJson(stageName: '')],
          'page': 0,
          'size': 20,
          'totalElements': 1,
          'totalPages': 1,
          'hasNext': false,
        }),
      );

      final result = await repository.getApplications(
        filter: const ApplicationFilter(),
        page: 0,
      );

      final app = (result as Ok<PagedList<Application>>).value.items.single;
      expect(app.companyName, '새벽소프트');
      expect(app.source, ApplicationSource.jasoseol);
      expect(app.stageType, StageType.practicalInterview);
      expect(app.result, ApplicationResult.inProgress);
      expect(app.deadline, DateTime(2026, 12, 31));
      expect(app.appliedAt, isNull);
      expect(app.stageName, isNull);
      expect(app.memo, isNull);
      expect(app.createdAt, DateTime(2026, 12, 2, 10));
      expect(app.jobPostingUri, Uri.parse('https://example.com/jobs/7'));
      expect(requests.single.url.queryParameters.containsKey('result'), false);
    });

    test('unknown result value is an unexpected response', () async {
      final repository = repositoryWith(
        (_) async => _json({
          'content': [_applicationJson(result: 'ON_HOLD')],
          'page': 0,
          'size': 20,
          'totalElements': 1,
          'totalPages': 1,
          'hasNext': false,
        }),
      );

      final result = await repository.getApplications(
        filter: const ApplicationFilter(),
        page: 0,
      );

      expect((result as Error).error, isA<UnexpectedResponseException>());
    });

    test('malformed body is an unexpected response', () async {
      final repository = repositoryWith(
        (_) async => http.Response('not json', 200),
      );

      final result = await repository.getApplications(
        filter: const ApplicationFilter(),
        page: 0,
      );

      expect((result as Error).error, isA<UnexpectedResponseException>());
    });
  });

  group('ProblemDetail mapping', () {
    test('400 maps field errors', () async {
      final repository = repositoryWith(
        (_) async => _problem(400, errors: {'stageType': '단계는 필수입니다.'}),
      );

      final result = await repository.changeStage(
        1,
        const StageChange(stageType: StageType.offer),
      );

      final error = (result as Error).error as ValidationException;
      expect(error.fieldErrors, {'stageType': '단계는 필수입니다.'});
      expect(error.debugMessage, '서버 상세 메시지');
    });

    test('400 without errors has an empty field map', () async {
      final repository = repositoryWith((_) async => _problem(400));

      final result = await repository.getApplication(1);

      expect(((result as Error).error as ValidationException).fieldErrors, {});
    });

    test('404 maps to NotFoundException', () async {
      final repository = repositoryWith((_) async => _problem(404));
      final result = await repository.getApplication(99);
      expect((result as Error).error, isA<NotFoundException>());
    });

    test('409 maps to ConflictException', () async {
      final repository = repositoryWith((_) async => _problem(409));
      final result = await repository.changeStage(
        1,
        const StageChange(stageType: StageType.offer),
      );
      expect((result as Error).error, isA<ConflictException>());
    });

    test('500 without a body maps to ServerException', () async {
      final repository = repositoryWith((_) async => http.Response('', 500));
      final result = await repository.getApplication(1);
      expect(((result as Error).error as ServerException).statusCode, 500);
    });

    test('connection failure maps to NetworkException', () async {
      final repository = repositoryWith(
        (_) async => throw http.ClientException('connection refused'),
      );
      final result = await repository.getApplication(1);
      expect((result as Error).error, isA<NetworkException>());
    });
  });

  group('mutations', () {
    test('changeStage sends a blank name as null', () async {
      final repository = repositoryWith(
        (_) async => _json(_applicationJson(stageName: null)),
      );

      await repository.changeStage(
        7,
        const StageChange(stageType: StageType.offer, stageName: '  '),
      );

      final request = requests.single;
      expect(request.method, 'PATCH');
      expect(request.url.path, '/applications/7/stage');
      expect(jsonDecode(request.body), {
        'stageType': 'OFFER',
        'stageName': null,
      });
    });

    test('changeResult sends the API value', () async {
      final repository = repositoryWith(
        (_) async => _json(_applicationJson(result: 'PASSED')),
      );

      final result = await repository.changeResult(7, ApplicationResult.passed);

      expect(requests.single.url.path, '/applications/7/result');
      expect(jsonDecode(requests.single.body), {'result': 'PASSED'});
      expect(
        (result as Ok<Application>).value.result,
        ApplicationResult.passed,
      );
    });

    test('createApplication sends trimmed values, LocalDate strings and '
        'nulls for blanks', () async {
      final repository = repositoryWith(
        (_) async => _json(_applicationJson(), 201),
      );

      final result = await repository.createApplication(
        ApplicationInput(
          companyName: '  새벽소프트 ',
          position: '백엔드 개발자',
          source: ApplicationSource.companySite,
          jobPostingUrl: ' ',
          deadline: DateTime(2026, 1, 5),
          appliedAt: null,
          memo: '  추천으로 지원\n',
        ),
        stage: const StageChange(stageType: StageType.applied, stageName: ''),
      );

      final request = requests.single;
      expect(request.method, 'POST');
      expect(request.url.path, '/applications');
      expect(jsonDecode(request.body), {
        'companyName': '새벽소프트',
        'position': '백엔드 개발자',
        'source': 'COMPANY_SITE',
        'jobPostingUrl': null,
        'deadline': '2026-01-05',
        'appliedAt': null,
        'stageType': 'APPLIED',
        'stageName': null,
        'memo': '추천으로 지원',
      });
      expect((result as Ok<Application>).value.id, 7);
    });

    test('updateApplication sends PUT without stage fields', () async {
      final repository = repositoryWith((_) async => _json(_applicationJson()));

      await repository.updateApplication(
        7,
        ApplicationInput(
          companyName: '새벽소프트',
          position: '백엔드 개발자',
          source: ApplicationSource.wanted,
          jobPostingUrl: 'https://example.com/jobs/7',
          appliedAt: DateTime(2026, 12, 2),
        ),
      );

      final request = requests.single;
      expect(request.method, 'PUT');
      expect(request.url.path, '/applications/7');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body.keys, isNot(contains('stageType')));
      expect(body.keys, isNot(contains('stageName')));
      expect(body['appliedAt'], '2026-12-02');
      expect(body['memo'], isNull);
      expect(body.containsKey('memo'), isTrue);
    });

    test('create maps 400 field errors', () async {
      final repository = repositoryWith(
        (_) async => _problem(400, errors: {'companyName': '회사명은 필수입니다.'}),
      );

      final result = await repository.createApplication(
        const ApplicationInput(
          companyName: ' ',
          position: 'p',
          source: ApplicationSource.etc,
        ),
        stage: const StageChange(stageType: StageType.applied),
      );

      expect(((result as Error).error as ValidationException).fieldErrors, {
        'companyName': '회사명은 필수입니다.',
      });
    });

    test('delete accepts an empty 200 body', () async {
      final repository = repositoryWith((_) async => http.Response('', 200));

      final result = await repository.deleteApplication(7);

      expect(requests.single.method, 'DELETE');
      expect(result, isA<Ok<void>>());
    });
  });

  group('InterviewRepositoryRemote', () {
    test('maps interviews and decodes UTF-8 Korean text', () async {
      final client = MockClient(
        (request) async => _json([
          {
            'id': 3,
            'applicationId': 7,
            'round': 2,
            'format': 'ONSITE',
            'interviewedAt': '2026-12-20T14:00:00',
            'review': '라이브 코딩 위주',
            'createdAt': '2026-12-20T18:00:00',
            'updatedAt': '2026-12-20T18:00:00',
          },
        ]),
      );
      final repository = InterviewRepositoryRemote(
        apiClient: ApiClient(baseUrl: _baseUrl, httpClient: client),
      );

      final result = await repository.getInterviews(7);

      final interview = (result as Ok<List<Interview>>).value.single;
      expect(interview.round, 2);
      expect(interview.format, InterviewFormat.onsite);
      expect(interview.interviewedAt, DateTime(2026, 12, 20, 14));
      expect(interview.interviewedAt.isUtc, isFalse);
      expect(interview.review, '라이브 코딩 위주');
    });

    Map<String, Object?> interviewJson() => {
      'id': 3,
      'applicationId': 7,
      'round': 2,
      'format': 'PHONE',
      'interviewedAt': '2026-12-20T09:05:00',
      'review': null,
      'createdAt': '2026-12-20T18:00:00',
      'updatedAt': '2026-12-20T18:00:00',
    };

    InterviewRepositoryRemote interviewRepositoryWith(
      Future<http.Response> Function(http.Request request) handler,
    ) {
      requests = [];
      return InterviewRepositoryRemote(
        apiClient: ApiClient(
          baseUrl: _baseUrl,
          httpClient: MockClient((request) {
            requests.add(request);
            return handler(request);
          }),
        ),
      );
    }

    test(
      'createInterview posts LocalDateTime without zone or millis',
      () async {
        final repository = interviewRepositoryWith(
          (_) async => _json(interviewJson(), 201),
        );

        final result = await repository.createInterview(
          7,
          InterviewInput(
            round: 2,
            format: InterviewFormat.phone,
            interviewedAt: DateTime(2026, 12, 20, 9, 5),
            review: '   ',
          ),
        );

        final request = requests.single;
        expect(request.method, 'POST');
        expect(request.url.path, '/applications/7/interviews');
        expect(jsonDecode(request.body), {
          'round': 2,
          'format': 'PHONE',
          'interviewedAt': '2026-12-20T09:05:00',
          'review': null,
        });
        expect((result as Ok<Interview>).value.id, 3);
      },
    );

    test('updateInterview puts to the nested path', () async {
      final repository = interviewRepositoryWith(
        (_) async => _json(interviewJson()),
      );

      await repository.updateInterview(
        7,
        3,
        InterviewInput(
          round: 1,
          format: InterviewFormat.onsite,
          interviewedAt: DateTime(2026, 12, 20, 14),
          review: ' 좋았다 ',
        ),
      );

      final request = requests.single;
      expect(request.method, 'PUT');
      expect(request.url.path, '/applications/7/interviews/3');
      expect((jsonDecode(request.body) as Map)['review'], '좋았다');
    });

    test('deleteInterview and 404 mapping', () async {
      final repository = interviewRepositoryWith((_) async => _problem(404));

      final result = await repository.deleteInterview(7, 3);

      expect(requests.single.method, 'DELETE');
      expect(requests.single.url.path, '/applications/7/interviews/3');
      expect((result as Error).error, isA<NotFoundException>());
    });
  });
}
