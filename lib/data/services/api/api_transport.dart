import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../domain/models/app_exception.dart';
import '../../../utils/result.dart';
import 'models/problem_detail_api_model.dart';

// Request and response handling shared by the API clients.

const jsonHeaders = {
  'Accept': 'application/json',
  'Content-Type': 'application/json; charset=utf-8',
};

/// Runs [request]; `Ok` for any HTTP status, [NetworkException] when there is
/// no response.
Future<Result<http.Response>> exchange(
  Future<http.Response> Function() request,
  Duration timeout,
) async {
  try {
    return Result.ok(await request().timeout(timeout));
  } on TimeoutException catch (e) {
    return Result.error(NetworkException('timeout: $e'));
  } on http.ClientException catch (e) {
    return Result.error(NetworkException(e.message));
  } on Exception catch (e) {
    // e.g. HandshakeException, which package:http does not wrap.
    return Result.error(NetworkException('${e.runtimeType}'));
  }
}

/// Maps a response to the model or a typed [AppException]. [parse] is `null`
/// for endpoints with an empty body.
///
/// Set [secretBody] when the body holds tokens: a [FormatException] quotes
/// its source, so only the error type is kept.
Result<T> mapResponse<T>(
  http.Response response,
  T Function(Object? json)? parse, {
  bool secretBody = false,
}) {
  final status = response.statusCode;
  if (status < 200 || status >= 300) return Result.error(_mapError(response));
  if (parse == null) return Result.ok(null as T);
  try {
    return Result.ok(parse(_decode(response)));
  } on Object catch (e) {
    // FormatException, TypeError or CheckedFromJsonException.
    return Result.error(
      UnexpectedResponseException(secretBody ? '${e.runtimeType}' : '$e'),
    );
  }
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
    401 => UnauthorizedException(detail),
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
