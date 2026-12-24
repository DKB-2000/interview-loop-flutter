import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:interview_loop/data/repositories/similar_question/similar_question_repository_remote.dart';
import 'package:interview_loop/data/services/api/api_client.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/domain/models/similar_group.dart';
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

Map<String, Object?> _groupJson({
  int groupId = 31,
  Object? averageRating = 2.6,
  List<Object?>? categories,
}) => {
  'groupId': groupId,
  'representativeContent': '트래픽이 갑자기 몰리면 어떻게 대응하나요?',
  'categories':
      categories ??
      [
        {'questionType': 'JOB', 'categoryName': '문제 해결 사례'},
        {'questionType': 'PERSONALITY', 'categoryName': '협업 경험'},
      ],
  'questionCount': 5,
  'companyCount': 4,
  'averageRating': averageRating,
  'lastAskedAt': '2026-12-18T10:30:00',
};

Map<String, Object?> _memberJson({int questionId = 21, Object? answer}) => {
  ..._itemJson(questionId: questionId),
  'answer': answer,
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

  group('similar groups', () {
    test('list maps every field in server order; no query params', () async {
      final repository = repositoryWith(
        _json([_groupJson(), _groupJson(groupId: 40, averageRating: null)]),
      );

      final result = await repository.getSimilarGroups();

      expect(requests.single.method, 'GET');
      expect(requests.single.url.path, '/similar-groups');
      expect(requests.single.url.query, isEmpty);
      final groups = (result as Ok<List<SimilarGroup>>).value;
      expect(groups.map((g) => g.groupId), [31, 40]);
      final first = groups.first;
      expect(first.representativeContent, '트래픽이 갑자기 몰리면 어떻게 대응하나요?');
      expect(first.categories.map((c) => c.questionType), [
        QuestionType.job,
        QuestionType.personality,
      ]);
      expect(first.mainCategory?.categoryName, '문제 해결 사례');
      expect(first.otherCategoryCount, 1);
      expect(first.questionCount, 5);
      expect(first.companyCount, 4);
      expect(first.averageRating?.raw, 2.6);
      expect(first.lastAskedAt, DateTime(2026, 12, 18, 10, 30));
      expect(first.lastAskedAt.isUtc, isFalse);
      expect(groups.last.averageRating, isNull);
    });

    test('integer average and empty categories', () async {
      final result = await repositoryWith(
        _json([_groupJson(averageRating: 3, categories: [])]),
      ).getSimilarGroups();
      final group = (result as Ok<List<SimilarGroup>>).value.single;
      expect(group.averageRating?.raw, 3.0);
      expect(group.mainCategory, isNull);
      expect(group.otherCategoryCount, 0);
    });

    test('an extra score field is ignored', () async {
      final result = await repositoryWith(
        _json([
          {..._groupJson(), 'score': 0.8},
        ]),
      ).getSimilarGroups();
      expect((result as Ok<List<SimilarGroup>>).value.single.groupId, 31);
    });

    test('detail maps the group and members (blank answer = null)', () async {
      final repository = repositoryWith(
        _json({
          'group': _groupJson(),
          'members': [
            _memberJson(answer: '큐를 두겠습니다.'),
            _memberJson(questionId: 22, answer: '  '),
            _memberJson(questionId: 23),
          ],
        }),
      );

      final result = await repository.getSimilarGroup(31);

      expect(requests.single.url.path, '/similar-groups/31');
      final detail = (result as Ok<SimilarGroupDetail>).value;
      expect(detail.group.groupId, 31);
      expect(detail.members.map((m) => m.question.questionId), [21, 22, 23]);
      final member = detail.members.first;
      expect(member.question.answer, '큐를 두겠습니다.');
      expect(member.question.content, '주문이 몰리면 어떻게 대응하나요?');
      expect(member.question.rating, 3);
      expect(member.question.interviewId, 4);
      expect(member.question.round, 1);
      expect(member.question.interviewedAt, DateTime(2026, 12, 18, 10, 30));
      expect(member.question.applicationId, 3);
      expect(member.question.companyName, '파랑물류테크');
      expect(member.question.position, '백엔드 개발자');
      expect(member.questionType, QuestionType.job);
      expect(member.categoryName, '문제 해결 사례');
      expect(detail.members[1].question.answer, isNull);
      expect(detail.members[2].question.answer, isNull);
    });

    test('a stale group id is NotFoundException', () async {
      final result = await repositoryWith(
        _json({'title': 'Not Found', 'status': 404, 'detail': '없음'}, 404),
      ).getSimilarGroup(99);
      expect((result as Error).error, isA<NotFoundException>());
    });

    test('unknown question type is UnexpectedResponseException', () async {
      final list = await repositoryWith(
        _json([
          _groupJson(
            categories: [
              {'questionType': 'CULTURE', 'categoryName': 'x'},
            ],
          ),
        ]),
      ).getSimilarGroups();
      expect((list as Error).error, isA<UnexpectedResponseException>());

      final detail = await repositoryWith(
        _json({
          'group': _groupJson(),
          'members': [
            {..._memberJson(), 'questionType': 'CULTURE'},
          ],
        }),
      ).getSimilarGroup(31);
      expect((detail as Error).error, isA<UnexpectedResponseException>());
    });
  });
}
