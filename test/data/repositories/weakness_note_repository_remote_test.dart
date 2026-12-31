import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:interview_loop/data/repositories/weakness_note/weakness_note_repository_remote.dart';
import 'package:interview_loop/data/services/api/api_client.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/weakness_note.dart';
import 'package:interview_loop/utils/result.dart';

Map<String, Object?> _json({int questionId = 7, Object? answer}) => {
  'questionId': questionId,
  'content': '이직하려는 이유가 무엇인가요?',
  'answer': answer,
  'rating': 2,
  'interviewId': 4,
  'round': 2,
  'interviewedAt': '2026-12-14T10:30:00',
  'applicationId': 3,
  'companyName': '새벽소프트',
  'position': '백엔드 개발자',
  'companyCount': 4,
  'prepared': true,
};

http.Response _response(Object? body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

void main() {
  late List<http.Request> requests;

  WeaknessNoteRepositoryRemote repositoryWith(http.Response response) {
    requests = [];
    return WeaknessNoteRepositoryRemote(
      apiClient: ApiClient(
        baseUrl: 'http://10.0.2.2:8080',
        httpClient: MockClient((request) async {
          requests.add(request);
          return response;
        }),
      ),
    );
  }

  test('list: GET /weakness-notes maps every field', () async {
    final repository = repositoryWith(
      _response([
        _json(answer: '성장'),
        _json(questionId: 8),
        _json(answer: ' '),
      ]),
    );

    final result = await repository.getWeaknessNotes();

    expect(requests.single.method, 'GET');
    expect(requests.single.url.path, '/weakness-notes');
    expect(requests.single.url.hasQuery, isFalse);
    final notes = (result as Ok<List<WeaknessNote>>).value;
    final question = notes.first.question;
    expect(question.questionId, 7);
    expect(question.content, '이직하려는 이유가 무엇인가요?');
    expect(question.answer, '성장');
    expect(question.rating, 2);
    expect(question.interviewId, 4);
    expect(question.round, 2);
    expect(question.interviewedAt, DateTime(2026, 12, 14, 10, 30));
    expect(question.applicationId, 3);
    expect(question.companyName, '새벽소프트');
    expect(question.position, '백엔드 개발자');
    expect(notes.first.companyCount, 4);
    expect(notes.first.prepared, isTrue);
    expect(notes[1].question.answer, isNull);
    expect(notes[2].question.answer, isNull);
  });

  test('list: a missing field is an unexpected response', () async {
    final result = await repositoryWith(
      _response([_json()..remove('prepared')]),
    ).getWeaknessNotes();
    expect((result as Error).error, isA<UnexpectedResponseException>());
  });

  for (final prepared in [true, false]) {
    test('PUT prepared=$prepared; 204 without a body is a success', () async {
      final repository = repositoryWith(http.Response('', 204));

      final result = await repository.setPrepared(7, prepared: prepared);

      expect(result, isA<Ok<void>>());
      expect(requests.single.method, 'PUT');
      expect(requests.single.url.path, '/questions/7/prepared');
      expect(jsonDecode(requests.single.body), {'prepared': prepared});
    });
  }

  test('PUT 404 is NotFoundException', () async {
    final result = await repositoryWith(_response({'status': 404}, 404))
        .setPrepared(7, prepared: true);
    expect((result as Error).error, isA<NotFoundException>());
  });
}
