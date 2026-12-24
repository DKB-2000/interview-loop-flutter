import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:interview_loop/data/repositories/similar_question/similar_question_repository_remote.dart';
import 'package:interview_loop/data/services/api/api_client.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/domain/models/similar_question.dart';
import 'package:interview_loop/utils/result.dart';

const _baseUrl = 'http://10.0.2.2:8080';

Map<String, Object?> _itemJson({
  int questionId = 21,
  String questionType = 'JOB',
}) => {
  'questionId': questionId,
  'content': '주문이 몰리면 어떻게 대응하나요?',
  'rating': 3,
  'questionType': questionType,
  'categoryName': '문제 해결 사례',
  'interviewId': 4,
  'round': 1,
  'interviewedAt': '2026-12-18T10:30:00',
  'applicationId': 3,
  'companyName': '파랑물류테크',
  'position': '백엔드 개발자',
};

http.Response _json(Object? body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  late List<http.Request> requests;

  SimilarQuestionRepositoryRemote repositoryWith(http.Response response) {
    requests = [];
    return SimilarQuestionRepositoryRemote(
      apiClient: ApiClient(
        baseUrl: _baseUrl,
        httpClient: MockClient((request) async {
          requests.add(request);
          return response;
        }),
      ),
    );
  }

  test('READY maps every field in server order; local date-time', () async {
    final repository = repositoryWith(
      _json({
        'status': 'READY',
        'items': [
          _itemJson(),
          _itemJson(questionId: 22, questionType: 'PERSONALITY'),
        ],
      }),
    );

    final result = await repository.getSimilarQuestions(7);

    expect(requests.single.method, 'GET');
    expect(requests.single.url.path, '/questions/7/similar');
    final value = (result as Ok<SimilarQuestions>).value;
    expect(value.status, SimilarStatus.ready);
    expect(value.items.map((i) => i.questionId), [21, 22]);
    final first = value.items.first;
    expect(first.content, '주문이 몰리면 어떻게 대응하나요?');
    expect(first.rating, 3);
    expect(first.questionType, QuestionType.job);
    expect(first.categoryName, '문제 해결 사례');
    expect(first.interviewId, 4);
    expect(first.round, 1);
    expect(first.interviewedAt, DateTime(2026, 12, 18, 10, 30));
    expect(first.interviewedAt.isUtc, isFalse);
    expect(first.applicationId, 3);
    expect(first.companyName, '파랑물류테크');
    expect(first.position, '백엔드 개발자');
    expect(value.items.last.questionType, QuestionType.personality);
  });

  test('PENDING with empty items; READY with none', () async {
    final pending = await repositoryWith(
      _json({'status': 'PENDING', 'items': <Object>[]}),
    ).getSimilarQuestions(7);
    expect(
      (pending as Ok<SimilarQuestions>).value.status,
      SimilarStatus.pending,
    );
    expect(pending.value.items, isEmpty);

    final none = await repositoryWith(
      _json({'status': 'READY', 'items': <Object>[]}),
    ).getSimilarQuestions(7);
    expect((none as Ok<SimilarQuestions>).value.status, SimilarStatus.ready);
    expect(none.value.items, isEmpty);
  });

  test('an extra score field is ignored', () async {
    final result = await repositoryWith(
      _json({
        'status': 'READY',
        'items': [
          {..._itemJson(), 'score': 0.91},
        ],
      }),
    ).getSimilarQuestions(7);
    expect((result as Ok<SimilarQuestions>).value.items.single.questionId, 21);
  });

  test('404 is NotFoundException', () async {
    final result = await repositoryWith(
      _json({'title': 'Not Found', 'status': 404, 'detail': '없음'}, 404),
    ).getSimilarQuestions(99);
    expect((result as Error).error, isA<NotFoundException>());
  });

  test('unknown status or type is UnexpectedResponseException', () async {
    final status = await repositoryWith(
      _json({'status': 'DONE', 'items': <Object>[]}),
    ).getSimilarQuestions(7);
    expect((status as Error).error, isA<UnexpectedResponseException>());

    final type = await repositoryWith(
      _json({
        'status': 'READY',
        'items': [_itemJson(questionType: 'CULTURE')],
      }),
    ).getSimilarQuestions(7);
    expect((type as Error).error, isA<UnexpectedResponseException>());

    final missing = await repositoryWith(_json({'status': 'READY'}))
        .getSimilarQuestions(7);
    expect((missing as Error).error, isA<UnexpectedResponseException>());
  });
}
