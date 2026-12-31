import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../domain/models/app_exception.dart';
import '../../../utils/result.dart';
import 'access_token_source.dart';
import 'api_transport.dart';
import 'models/application_api_model.dart';
import 'models/auth_api_model.dart';
import 'models/category_api_model.dart';
import 'models/interview_api_model.dart';
import 'models/page_response_api_model.dart';
import 'models/question_api_model.dart';
import 'models/repeated_question_api_model.dart';
import 'models/similar_group_api_model.dart';
import 'models/similar_question_api_model.dart';
import 'models/weakness_note_api_model.dart';

/// Stateless HTTP wrapper for the interview-loop REST API.
///
/// Every method returns a [Result]; failures are typed [AppException]s
/// (network, 400 with field errors, 401, 404, 409, other status, bad body).
///
/// While there is a session, requests carry `Authorization: Bearer`; a 401
/// renews the token and retries once. Without a session (or without an
/// [AccessTokenSource]) requests are sent without the header. The `/auth/*`
/// endpoints are in `AuthApiClient`, which never sends it.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this._httpClient,
    this._accessTokens,
    this._timeout = const Duration(seconds: 15),
  }) : _baseUri = Uri.parse(baseUrl);

  final Uri _baseUri;
  final http.Client _httpClient;
  final AccessTokenSource? _accessTokens;
  final Duration _timeout;

  /// `GET /applications`. Null filters are omitted (전체).
  Future<Result<PageResponseApiModel<ApplicationApiModel>>> getApplications({
    String? result,
    String? stageType,
    required int page,
    required int size,
    required String sort,
  }) {
    return _send(
      (headers) => _httpClient.get(
        _uri('/applications', {
          'result': ?result,
          'stageType': ?stageType,
          'page': '$page',
          'size': '$size',
          'sort': sort,
        }),
        headers: headers,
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
      (headers) => _httpClient.get(_uri('/applications/$id'), headers: headers),
      (json) => ApplicationApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /applications`.
  Future<Result<ApplicationApiModel>> postApplication(
    ApplicationCreateRequestApiModel request,
  ) {
    return _send(
      (headers) => _httpClient.post(
        _uri('/applications'),
        headers: headers,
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
      (headers) => _httpClient.put(
        _uri('/applications/$id'),
        headers: headers,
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
      (headers) => _httpClient.patch(
        _uri('/applications/$id/result'),
        headers: headers,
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
      (headers) => _httpClient.patch(
        _uri('/applications/$id/stage'),
        headers: headers,
        body: jsonEncode(request.toJson()),
      ),
      (json) => ApplicationApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `DELETE /applications/{id}` (also deletes its interviews).
  Future<Result<void>> deleteApplication(int id) {
    return _send<void>(
      (headers) =>
          _httpClient.delete(_uri('/applications/$id'), headers: headers),
      null,
    );
  }

  /// `GET /applications/{applicationId}/interviews`, sorted by
  /// `interviewedAt` ascending.
  Future<Result<List<InterviewApiModel>>> getInterviews(int applicationId) {
    return _send(
      (headers) => _httpClient.get(
        _uri('/applications/$applicationId/interviews'),
        headers: headers,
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
      (headers) => _httpClient.post(
        _uri('/applications/$applicationId/interviews'),
        headers: headers,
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
      (headers) => _httpClient.put(
        _uri('/applications/$applicationId/interviews/$interviewId'),
        headers: headers,
        body: jsonEncode(request.toJson()),
      ),
      (json) => InterviewApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `DELETE /applications/{applicationId}/interviews/{interviewId}` (also
  /// deletes its questions).
  Future<Result<void>> deleteInterview(int applicationId, int interviewId) {
    return _send<void>(
      (headers) => _httpClient.delete(
        _uri('/applications/$applicationId/interviews/$interviewId'),
        headers: headers,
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
      (headers) => _httpClient.get(
        _uri('/applications/$applicationId/interviews/$interviewId'),
        headers: headers,
      ),
      (json) => InterviewApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /interviews/{interviewId}/questions`, in input order (id asc).
  Future<Result<List<QuestionApiModel>>> getQuestions(int interviewId) {
    return _send(
      (headers) => _httpClient.get(
        _uri('/interviews/$interviewId/questions'),
        headers: headers,
      ),
      (json) => _list(json, QuestionApiModel.fromJson),
    );
  }

  /// `GET /questions/{id}`.
  Future<Result<QuestionApiModel>> getQuestion(int id) {
    return _send(
      (headers) => _httpClient.get(_uri('/questions/$id'), headers: headers),
      (json) => QuestionApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /interviews/{interviewId}/questions`.
  Future<Result<QuestionApiModel>> postQuestion(
    int interviewId,
    QuestionRequestApiModel request,
  ) {
    return _send(
      (headers) => _httpClient.post(
        _uri('/interviews/$interviewId/questions'),
        headers: headers,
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
      (headers) => _httpClient.put(
        _uri('/questions/$id'),
        headers: headers,
        body: jsonEncode(request.toJson()),
      ),
      (json) => QuestionApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `DELETE /questions/{id}`.
  Future<Result<void>> deleteQuestion(int id) {
    return _send<void>(
      (headers) => _httpClient.delete(_uri('/questions/$id'), headers: headers),
      null,
    );
  }

  /// `GET /questions/{id}/similar`: up to 10 candidates, best first, with
  /// `PENDING` while the question's vector is not computed. 404 for an
  /// unknown question.
  Future<Result<SimilarQuestionsApiModel>> getSimilarQuestions(int id) {
    return _send(
      (headers) =>
          _httpClient.get(_uri('/questions/$id/similar'), headers: headers),
      (json) => SimilarQuestionsApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /similar-groups`: groups of 2+ similarly worded questions, most
  /// companies first (then lower average, null last; then most recent).
  /// Recomputed on every request.
  Future<Result<List<SimilarGroupApiModel>>> getSimilarGroups() {
    return _send(
      (headers) => _httpClient.get(_uri('/similar-groups'), headers: headers),
      (json) => _list(json, SimilarGroupApiModel.fromJson),
    );
  }

  /// `GET /similar-groups/{groupId}`: the group and its members, newest
  /// interview first. 404 when the group no longer exists.
  Future<Result<SimilarGroupDetailApiModel>> getSimilarGroup(int groupId) {
    return _send(
      (headers) =>
          _httpClient.get(_uri('/similar-groups/$groupId'), headers: headers),
      (json) =>
          SimilarGroupDetailApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /categories` (all types): 인성 → 직무 → 기타, built-in first, then
  /// creation order.
  Future<Result<List<CategoryApiModel>>> getCategories() {
    return _send(
      (headers) => _httpClient.get(_uri('/categories'), headers: headers),
      (json) => _list(json, CategoryApiModel.fromJson),
    );
  }

  /// `POST /categories`. 409 when the name exists within the type.
  Future<Result<CategoryApiModel>> postCategory(
    CategoryCreateRequestApiModel request,
  ) {
    return _send(
      (headers) => _httpClient.post(
        _uri('/categories'),
        headers: headers,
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
      (headers) => _httpClient.put(
        _uri('/categories/$id'),
        headers: headers,
        body: jsonEncode(request.toJson()),
      ),
      (json) => CategoryApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `DELETE /categories/{id}`. 409 for a built-in category or one used by
  /// a question; 404 when it was already deleted.
  Future<Result<void>> deleteCategory(int id) {
    return _send<void>(
      (headers) =>
          _httpClient.delete(_uri('/categories/$id'), headers: headers),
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
      (headers) => _httpClient.get(
        _uri('/repeated-questions', {'type': ?type, 'minCount': '$minCount'}),
        headers: headers,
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
      (headers) => _httpClient.get(
        _uri('/repeated-questions/$categoryId'),
        headers: headers,
      ),
      (json) => _list(json, AskedQuestionApiModel.fromJson),
    );
  }

  /// `GET /weakness-notes`: every question rated 2 or lower (no paging).
  Future<Result<List<WeaknessNoteApiModel>>> getWeaknessNotes() {
    return _send(
      (headers) => _httpClient.get(_uri('/weakness-notes'), headers: headers),
      (json) => _list(json, WeaknessNoteApiModel.fromJson),
    );
  }

  /// `PUT /questions/{id}/prepared` (idempotent, 204). 404 when the question
  /// was deleted.
  Future<Result<void>> putPrepared(int id, PreparedRequestApiModel request) {
    return _send<void>(
      (headers) => _httpClient.put(
        _uri('/questions/$id/prepared'),
        headers: headers,
        body: jsonEncode(request.toJson()),
      ),
      null,
    );
  }

  /// `GET /me`: the signed-in account.
  Future<Result<AccountApiModel>> getMe() {
    return _send(
      (headers) => _httpClient.get(_uri('/me'), headers: headers),
      (json) => AccountApiModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `DELETE /me`: deletes the account and all its data.
  Future<Result<void>> deleteMe() {
    return _send<void>(
      (headers) => _httpClient.delete(_uri('/me'), headers: headers),
      null,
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
  ///
  /// [request] runs again with the new token when the first one is rejected.
  /// If the token cannot be renewed, the reason is returned, so a network
  /// failure during the refresh stays a [NetworkException].
  Future<Result<T>> _send<T>(
    Future<http.Response> Function(Map<String, String> headers) request,
    T Function(Object? json)? parse,
  ) async {
    Future<Result<http.Response>> attempt(AccessToken? token) => exchange(
      () => request({
        ...jsonHeaders,
        if (token != null) 'Authorization': 'Bearer ${token.value}',
      }),
      _timeout,
    );

    final token = await _accessTokens?.current();
    var response = await attempt(token);
    if (response case Ok(value: http.Response(statusCode: 401))
        when token != null) {
      switch (await _accessTokens!.renew(token)) {
        case Ok(value: final renewed):
          response = await attempt(renewed);
        case Error(:final error):
          return Result.error(error);
      }
    }
    return switch (response) {
      Ok(:final value) => mapResponse(value, parse),
      Error(:final error) => Result.error(error),
    };
  }
}
