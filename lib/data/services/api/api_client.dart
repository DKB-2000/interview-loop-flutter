import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../domain/models/app_exception.dart';
import '../../../utils/result.dart';
import 'models/application_api_model.dart';
import 'models/category_api_model.dart';
import 'models/interview_api_model.dart';
import 'models/page_response_api_model.dart';
import 'models/problem_detail_api_model.dart';
import 'models/question_api_model.dart';
import 'models/repeated_question_api_model.dart';
import 'models/similar_group_api_model.dart';
import 'models/similar_question_api_model.dart';

/// Stateless HTTP wrapper for the interview-loop REST API.
///
/// Every method returns a [Result]; failures are typed [AppException]s
/// (network, 400 with field errors, 404, 409, other status, bad body).
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this._httpClient,
    this._timeout = const Duration(seconds: 15),
  }) : _baseUri = Uri.parse(baseUrl);

  final Uri _baseUri;
  final http.Client _httpClient;
  final Duration _timeout;

  static const _jsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=utf-8',
  };

  /// `GET /applications`. Null filters are omitted (전체).
  Future<Result<PageResponseApiModel<ApplicationApiModel>>> getApplications({
    String? result,
    String? stageType,
    required int page,
    required int size,
    required String sort,
  }) {
    return _send(
      () => _httpClient.get(
        _uri('/applications', {
          'result': ?result,
          'stageType': ?stageType,
          'page': '$page',
          'size': '$size',
          'sort': sort,
        }),
        headers: _jsonHeaders,
      ),
      (json) => PageResponseApiModel<ApplicationApiModel>.fromJson(
        json as Map<String, dynamic>,
        (item) => ApplicationApiModel.fromJson(item as Map<String, dynamic>),
      ),
    );
  }

  /// `GET /applications/{id}`.
  Future<Result<ApplicationApiModel>> getApplication(int id) {
    return _send(
      () => _httpClient.get(_uri('/applications/$id'), headers: _jsonHeaders),
      (json) => ApplicationApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /applications`.
  Future<Result<ApplicationApiModel>> postApplication(
    ApplicationCreateRequestApiModel request,
  ) {
    return _send(
      () => _httpClient.post(
        _uri('/applications'),
        headers: _jsonHeaders,
        body: jsonEncode(request.toJson()),
      ),
      (json) => ApplicationApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /applications/{id}` (no stage fields).
  Future<Result<ApplicationApiModel>> putApplication(
    int id,
    ApplicationUpdateRequestApiModel request,
  ) {
    return _send(
      () => _httpClient.put(
        _uri('/applications/$id'),
        headers: _jsonHeaders,
        body: jsonEncode(request.toJson()),
      ),
      (json) => ApplicationApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PATCH /applications/{id}/result`.
  Future<Result<ApplicationApiModel>> patchApplicationResult(
    int id,
    ResultUpdateRequestApiModel request,
  ) {
    return _send(
      () => _httpClient.patch(
        _uri('/applications/$id/result'),
        headers: _jsonHeaders,
        body: jsonEncode(request.toJson()),
      ),
      (json) => ApplicationApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PATCH /applications/{id}/stage`. 409 when the result is final.
  Future<Result<ApplicationApiModel>> patchApplicationStage(
    int id,
    StageUpdateRequestApiModel request,
  ) {
    return _send(
      () => _httpClient.patch(
        _uri('/applications/$id/stage'),
        headers: _jsonHeaders,
        body: jsonEncode(request.toJson()),
      ),
      (json) => ApplicationApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `DELETE /applications/{id}` (also deletes its interviews).
  Future<Result<void>> deleteApplication(int id) {
    return _send<void>(
      () =>
          _httpClient.delete(_uri('/applications/$id'), headers: _jsonHeaders),
      null,
    );
  }

  /// `GET /applications/{applicationId}/interviews`, sorted by
  /// `interviewedAt` ascending.
  Future<Result<List<InterviewApiModel>>> getInterviews(int applicationId) {
    return _send(
      () => _httpClient.get(
        _uri('/applications/$applicationId/interviews'),
        headers: _jsonHeaders,
      ),
      (json) => (json as List<dynamic>)
          .map((e) => InterviewApiModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// `POST /applications/{applicationId}/interviews`.
  Future<Result<InterviewApiModel>> postInterview(
    int applicationId,
    InterviewRequestApiModel request,
  ) {
    return _send(
      () => _httpClient.post(
        _uri('/applications/$applicationId/interviews'),
        headers: _jsonHeaders,
        body: jsonEncode(request.toJson()),
      ),
      (json) => InterviewApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /applications/{applicationId}/interviews/{interviewId}`.
  Future<Result<InterviewApiModel>> putInterview(
    int applicationId,
    int interviewId,
    InterviewRequestApiModel request,
  ) {
    return _send(
      () => _httpClient.put(
        _uri('/applications/$applicationId/interviews/$interviewId'),
        headers: _jsonHeaders,
        body: jsonEncode(request.toJson()),
      ),
      (json) => InterviewApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `DELETE /applications/{applicationId}/interviews/{interviewId}` (also
  /// deletes its questions).
  Future<Result<void>> deleteInterview(int applicationId, int interviewId) {
    return _send<void>(
      () => _httpClient.delete(
        _uri('/applications/$applicationId/interviews/$interviewId'),
        headers: _jsonHeaders,
      ),
      null,
    );
  }

  /// `GET /applications/{applicationId}/interviews/{interviewId}` (404 when
  /// the interview does not belong to that application).
  Future<Result<InterviewApiModel>> getInterview(
    int applicationId,
    int interviewId,
  ) {
    return _send(
      () => _httpClient.get(
        _uri('/applications/$applicationId/interviews/$interviewId'),
        headers: _jsonHeaders,
      ),
      (json) => InterviewApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /interviews/{interviewId}/questions`, in input order (id asc).
  Future<Result<List<QuestionApiModel>>> getQuestions(int interviewId) {
    return _send(
      () => _httpClient.get(
        _uri('/interviews/$interviewId/questions'),
        headers: _jsonHeaders,
      ),
      (json) => _list(json, QuestionApiModel.fromJson),
    );
  }

  /// `GET /questions/{id}`.
  Future<Result<QuestionApiModel>> getQuestion(int id) {
    return _send(
      () => _httpClient.get(_uri('/questions/$id'), headers: _jsonHeaders),
      (json) => QuestionApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /interviews/{interviewId}/questions`.
  Future<Result<QuestionApiModel>> postQuestion(
    int interviewId,
    QuestionRequestApiModel request,
  ) {
    return _send(
      () => _httpClient.post(
        _uri('/interviews/$interviewId/questions'),
        headers: _jsonHeaders,
        body: jsonEncode(request.toJson()),
      ),
      (json) => QuestionApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /questions/{id}`.
  Future<Result<QuestionApiModel>> putQuestion(
    int id,
    QuestionRequestApiModel request,
  ) {
    return _send(
      () => _httpClient.put(
        _uri('/questions/$id'),
        headers: _jsonHeaders,
        body: jsonEncode(request.toJson()),
      ),
      (json) => QuestionApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `DELETE /questions/{id}`.
  Future<Result<void>> deleteQuestion(int id) {
    return _send<void>(
      () => _httpClient.delete(_uri('/questions/$id'), headers: _jsonHeaders),
      null,
    );
  }

  /// `GET /questions/{id}/similar`: up to 10 candidates, best first, with
  /// `PENDING` while the question's vector is not computed. 404 for an
  /// unknown question.
  Future<Result<SimilarQuestionsApiModel>> getSimilarQuestions(int id) {
    return _send(
      () => _httpClient.get(
        _uri('/questions/$id/similar'),
        headers: _jsonHeaders,
      ),
      (json) => SimilarQuestionsApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /similar-groups`: groups of 2+ similarly worded questions, most
  /// companies first (then lower average, null last; then most recent).
  /// Recomputed on every request.
  Future<Result<List<SimilarGroupApiModel>>> getSimilarGroups() {
    return _send(
      () => _httpClient.get(_uri('/similar-groups'), headers: _jsonHeaders),
      (json) => _list(json, SimilarGroupApiModel.fromJson),
    );
  }

  /// `GET /similar-groups/{groupId}`: the group and its members, newest
  /// interview first. 404 when the group no longer exists.
  Future<Result<SimilarGroupDetailApiModel>> getSimilarGroup(int groupId) {
    return _send(
      () => _httpClient.get(
        _uri('/similar-groups/$groupId'),
        headers: _jsonHeaders,
      ),
      (json) =>
          SimilarGroupDetailApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /categories` (all types): 인성 → 직무 → 기타, built-in first, then
  /// creation order.
  Future<Result<List<CategoryApiModel>>> getCategories() {
    return _send(
      () => _httpClient.get(_uri('/categories'), headers: _jsonHeaders),
      (json) => _list(json, CategoryApiModel.fromJson),
    );
  }

  /// `POST /categories`. 409 when the name exists within the type.
  Future<Result<CategoryApiModel>> postCategory(
    CategoryCreateRequestApiModel request,
  ) {
    return _send(
      () => _httpClient.post(
        _uri('/categories'),
        headers: _jsonHeaders,
        body: jsonEncode(request.toJson()),
      ),
      (json) => CategoryApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /categories/{id}`. 409 for a built-in category or a duplicate
  /// name within the type; 404 when it was deleted.
  Future<Result<CategoryApiModel>> putCategory(
    int id,
    CategoryUpdateRequestApiModel request,
  ) {
    return _send(
      () => _httpClient.put(
        _uri('/categories/$id'),
        headers: _jsonHeaders,
        body: jsonEncode(request.toJson()),
      ),
      (json) => CategoryApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `DELETE /categories/{id}`. 409 for a built-in category or one used by
  /// a question; 404 when it was already deleted.
  Future<Result<void>> deleteCategory(int id) {
    return _send<void>(
      () => _httpClient.delete(_uri('/categories/$id'), headers: _jsonHeaders),
      null,
    );
  }

  /// `GET /repeated-questions?minCount=&type=`. A null [type] is omitted
  /// (전체).
  Future<Result<List<RepeatedCategoryApiModel>>> getRepeatedCategories({
    String? type,
    required int minCount,
  }) {
    return _send(
      () => _httpClient.get(
        _uri('/repeated-questions', {'type': ?type, 'minCount': '$minCount'}),
        headers: _jsonHeaders,
      ),
      (json) => _list(json, RepeatedCategoryApiModel.fromJson),
    );
  }

  /// `GET /repeated-questions/{categoryId}`, newest interview first. 404 for
  /// an unknown category.
  Future<Result<List<AskedQuestionApiModel>>> getCategoryQuestions(
    int categoryId,
  ) {
    return _send(
      () => _httpClient.get(
        _uri('/repeated-questions/$categoryId'),
        headers: _jsonHeaders,
      ),
      (json) => _list(json, AskedQuestionApiModel.fromJson),
    );
  }

  static List<T> _list<T>(
    Object? json,
    T Function(Map<String, dynamic> json) fromJson,
  ) => (json as List<dynamic>)
      .map((e) => fromJson(e as Map<String, dynamic>))
      .toList();

  Uri _uri(String path, [Map<String, String>? query]) => _baseUri.replace(
    path: '${_baseUri.path}$path',
    queryParameters: query == null || query.isEmpty ? null : query,
  );

  /// Sends a request and maps the response. [parse] is `null` for endpoints
  /// with an empty body.
  Future<Result<T>> _send<T>(
    Future<http.Response> Function() request,
    T Function(Object? json)? parse,
  ) async {
    final http.Response response;
    try {
      response = await request().timeout(_timeout);
    } on TimeoutException catch (e) {
      return Result.error(NetworkException('timeout: $e'));
    } on http.ClientException catch (e) {
      return Result.error(NetworkException(e.message));
    }

    final status = response.statusCode;
    if (status >= 200 && status < 300) {
      if (parse == null) return Result.ok(null as T);
      try {
        return Result.ok(parse(_decode(response)));
      } on Object catch (e) {
        // FormatException, TypeError or CheckedFromJsonException.
        return Result.error(UnexpectedResponseException('$e'));
      }
    }
    return Result.error(_mapError(response));
  }

  Object? _decode(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes));

  AppException _mapError(http.Response response) {
    final problem = _tryParseProblem(response);
    final detail = problem?.detail;
    return switch (response.statusCode) {
      400 => ValidationException(
        fieldErrors: {
          for (final entry
              in (problem?.errors ?? const <String, dynamic>{}).entries)
            entry.key: '${entry.value}',
        },
        debugMessage: detail,
      ),
      404 => NotFoundException(detail),
      409 => ConflictException(detail),
      final code => ServerException(statusCode: code, debugMessage: detail),
    };
  }

  ProblemDetailApiModel? _tryParseProblem(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      final json = _decode(response);
      return json is Map<String, dynamic>
          ? ProblemDetailApiModel.fromJson(json)
          : null;
    } on Object {
      return null;
    }
  }
}
