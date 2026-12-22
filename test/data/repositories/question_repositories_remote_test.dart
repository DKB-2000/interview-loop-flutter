import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:interview_loop/data/repositories/category/category_repository_remote.dart';
import 'package:interview_loop/data/repositories/interview/interview_repository_remote.dart';
import 'package:interview_loop/data/repositories/question/question_repository_remote.dart';
import 'package:interview_loop/data/repositories/repeated_question/repeated_question_repository_remote.dart';
import 'package:interview_loop/data/services/api/api_client.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/utils/result.dart';

const _baseUrl = 'http://10.0.2.2:8080';

Map<String, Object?> _questionJson({
  int id = 3,
  String questionType = 'JOB',
  String? answer = '커넥션 풀을 조정했습니다.',
}) => {
  'id': id,
  'interviewId': 5,
  'questionType': questionType,
  'categoryId': 11,
  'categoryName': '문제 해결 사례',
  'content': '장애를 해결한 경험은?',
  'answer': answer,
  'rating': 2,
  'createdAt': '2026-12-16T10:00:00',
  'updatedAt': '2026-12-16T10:00:00',
};

http.Response _json(Object? body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

http.Response _problem(int status, {Map<String, String>? errors}) => _json({
  'title': 'Error',
  'status': status,
  'detail': '서버 상세 메시지',
  'errors': ?errors,
}, status);

void main() {
  late List<http.Request> requests;

  ApiClient clientWith(
    Future<http.Response> Function(http.Request request) handler,
  ) {
    requests = [];
    return ApiClient(
      baseUrl: _baseUrl,
      httpClient: MockClient((request) {
        requests.add(request);
        return handler(request);
      }),
    );
  }

  group('QuestionRepositoryRemote', () {
    test(
      'lists questions of an interview and maps type and blank answer',
      () async {
        final repository = QuestionRepositoryRemote(
          apiClient: clientWith(
            (_) async => _json([
              _questionJson(),
              _questionJson(id: 4, questionType: 'PERSONALITY', answer: '  '),
            ]),
          ),
        );

        final result = await repository.getQuestions(5);

        expect(requests.single.url.path, '/interviews/5/questions');
        final list = (result as Ok<List<Question>>).value;
        expect(list.map((q) => q.questionType), [
          QuestionType.job,
          QuestionType.personality,
        ]);
        expect(list.first.categoryName, '문제 해결 사례');
        expect(list.last.answer, isNull);
      },
    );

    test('create sends trimmed content and null for a blank answer', () async {
      final repository = QuestionRepositoryRemote(
        apiClient: clientWith((_) async => _json(_questionJson())),
      );

      await repository.createQuestion(
        5,
        const QuestionInput(
          categoryId: 11,
          content: '  장애를 해결한 경험은?  ',
          answer: '   ',
          rating: 2,
        ),
      );

      final request = requests.single;
      expect(request.method, 'POST');
      expect(request.url.path, '/interviews/5/questions');
      expect(jsonDecode(request.body), {
        'categoryId': 11,
        'content': '장애를 해결한 경험은?',
        'answer': null,
        'rating': 2,
      });
    });

    test('update 400 keeps field errors; unknown type is unexpected', () async {
      final repository = QuestionRepositoryRemote(
        apiClient: clientWith(
          (request) async => request.method == 'PUT'
              ? _problem(400, errors: {'content': '질문을 입력하세요.'})
              : _json(_questionJson(questionType: 'CULTURE')),
        ),
      );

      final update = await repository.updateQuestion(
        3,
        const QuestionInput(categoryId: 11, content: '', rating: 2),
      );
      expect(requests.single.url.path, '/questions/3');
      expect(
        (update as Error).error,
        isA<ValidationException>().having((e) => e.fieldErrors, 'fieldErrors', {
          'content': '질문을 입력하세요.',
        }),
      );

      final get = await repository.getQuestion(3);
      expect((get as Error).error, isA<UnexpectedResponseException>());
    });

    test('delete 404 is NotFoundException', () async {
      final repository = QuestionRepositoryRemote(
        apiClient: clientWith((_) async => _problem(404)),
      );

      final result = await repository.deleteQuestion(3);

      expect(requests.single.method, 'DELETE');
      expect((result as Error).error, isA<NotFoundException>());
    });
  });

  group('CategoryRepositoryRemote', () {
    test('lists every type without a type param', () async {
      final repository = CategoryRepositoryRemote(
        apiClient: clientWith(
          (_) async => _json([
            {'id': 1, 'type': 'PERSONALITY', 'name': '자기소개', 'builtIn': true},
            {'id': 18, 'type': 'ETC', 'name': '코딩 테스트 후기', 'builtIn': false},
          ]),
        ),
      );

      final result = await repository.getCategories();

      expect(requests.single.url.toString(), '$_baseUrl/categories');
      final list = (result as Ok).value;
      expect(list.last.type, QuestionType.etc);
      expect(list.last.builtIn, isFalse);
    });

    test('create trims the name; 409 is ConflictException', () async {
      final repository = CategoryRepositoryRemote(
        apiClient: clientWith((_) async => _problem(409)),
      );

      final result = await repository.createCategory(
        QuestionType.job,
        '  시스템 설계 ',
      );

      expect(jsonDecode(requests.single.body), {
        'type': 'JOB',
        'name': '시스템 설계',
      });
      expect((result as Error).error, isA<ConflictException>());
    });

    test('rename PUTs the trimmed name and maps the response', () async {
      final repository = CategoryRepositoryRemote(
        apiClient: clientWith(
          (_) async => _json({
            'id': 18,
            'type': 'JOB',
            'name': '분산 시스템',
            'builtIn': false,
          }),
        ),
      );

      final result = await repository.renameCategory(18, ' 분산 시스템 ');

      final request = requests.single;
      expect(request.method, 'PUT');
      expect(request.url.path, '/categories/18');
      expect(jsonDecode(request.body), {'name': '분산 시스템'});
      final category = (result as Ok).value;
      expect(category.name, '분산 시스템');
      expect(category.type, QuestionType.job);
    });

    test('rename 400 keeps the name error; 404 is NotFoundException', () async {
      var status = 400;
      final repository = CategoryRepositoryRemote(
        apiClient: clientWith(
          (_) async => status == 400
              ? _problem(400, errors: {'name': '카테고리 이름을 입력하세요.'})
              : _problem(status),
        ),
      );

      final invalid = await repository.renameCategory(18, ' ');
      expect(((invalid as Error).error as ValidationException).fieldErrors, {
        'name': '카테고리 이름을 입력하세요.',
      });

      status = 404;
      final gone = await repository.renameCategory(18, '새 이름');
      expect((gone as Error).error, isA<NotFoundException>());
    });

    test('delete sends DELETE; 409 (in use) is ConflictException', () async {
      var status = 200;
      final repository = CategoryRepositoryRemote(
        apiClient: clientWith(
          (_) async =>
              status == 200 ? http.Response('', 200) : _problem(status),
        ),
      );

      final deleted = await repository.deleteCategory(18);
      expect(requests.single.method, 'DELETE');
      expect(requests.single.url.path, '/categories/18');
      expect(deleted, isA<Ok<void>>());

      status = 409;
      final inUse = await repository.deleteCategory(18);
      expect((inUse as Error).error, isA<ConflictException>());
    });
  });

  group('RepeatedQuestionRepositoryRemote', () {
    test('list sends minCount and type; keeps the raw average', () async {
      final repository = RepeatedQuestionRepositoryRemote(
        apiClient: clientWith(
          (_) async => _json([
            {
              'categoryId': 7,
              'questionType': 'PERSONALITY',
              'categoryName': '이직 사유',
              'questionCount': 5,
              'companyCount': 4,
              'averageRating': 1.75,
              'lastAskedAt': '2026-12-13T14:00:00',
            },
          ]),
        ),
      );

      final result = await repository.getRepeatedCategories(
        type: QuestionType.personality,
      );

      expect(requests.single.url.path, '/repeated-questions');
      expect(requests.single.url.queryParameters, {
        'type': 'PERSONALITY',
        'minCount': '2',
      });
      final item = (result as Ok).value.single;
      expect(item.averageRating.raw, 1.75);
      expect(item.lastAskedAt, DateTime(2026, 12, 13, 14));
    });

    test('전체 omits type; an integer average still parses', () async {
      final repository = RepeatedQuestionRepositoryRemote(
        apiClient: clientWith(
          (_) async => _json([
            {
              'categoryId': 10,
              'questionType': 'JOB',
              'categoryName': '전문 지식',
              'questionCount': 2,
              'companyCount': 2,
              'averageRating': 4,
              'lastAskedAt': '2026-12-01T10:00:00',
            },
          ]),
        ),
      );

      final result = await repository.getRepeatedCategories();

      expect(requests.single.url.queryParameters, {'minCount': '2'});
      expect((result as Ok).value.single.averageRating.raw, 4.0);
    });

    test('category detail maps items; 404 for an unknown category', () async {
      var call = 0;
      final repository = RepeatedQuestionRepositoryRemote(
        apiClient: clientWith(
          (_) async => call++ == 0
              ? _json([
                  {
                    'questionId': 3,
                    'content': '이직 사유는?',
                    'answer': null,
                    'rating': 1,
                    'interviewId': 5,
                    'round': 2,
                    'interviewedAt': '2026-12-13T14:00:00',
                    'applicationId': 1,
                    'companyName': '새벽소프트',
                    'position': '백엔드 개발자',
                  },
                ])
              : _problem(404),
        ),
      );

      final ok = await repository.getCategoryQuestions(7);
      expect(requests.single.url.path, '/repeated-questions/7');
      final item = (ok as Ok).value.single;
      expect(item.companyName, '새벽소프트');
      expect(item.answer, isNull);

      final missing = await repository.getCategoryQuestions(99);
      expect((missing as Error).error, isA<NotFoundException>());
    });
  });

  test('InterviewRepositoryRemote.getInterview reads one interview', () async {
    final repository = InterviewRepositoryRemote(
      apiClient: clientWith(
        (_) async => _json({
          'id': 5,
          'applicationId': 1,
          'round': 2,
          'format': 'VIDEO',
          'interviewedAt': '2026-12-13T14:30:00',
          'review': null,
        }),
      ),
    );

    final result = await repository.getInterview(1, 5);

    expect(requests.single.url.path, '/applications/1/interviews/5');
    expect((result as Ok).value.round, 2);
  });
}
