import 'dart:async';

import 'package:flutter/foundation.dart' hide Category;
import 'package:interview_loop/config/dependencies.dart';
import 'package:interview_loop/data/repositories/app_info/app_info_repository.dart';
import 'package:interview_loop/data/repositories/application/application_repository.dart';
import 'package:interview_loop/data/repositories/auth/auth_repository.dart';
import 'package:interview_loop/data/repositories/category/category_repository.dart';
import 'package:interview_loop/data/repositories/interview/interview_repository.dart';
import 'package:interview_loop/data/repositories/question/question_repository.dart';
import 'package:interview_loop/data/repositories/repeated_question/repeated_question_repository.dart';
import 'package:interview_loop/data/repositories/similar_question/similar_question_repository.dart';
import 'package:interview_loop/data/repositories/weakness_note/weakness_note_repository.dart';
import 'package:interview_loop/domain/models/app_exception.dart';
import 'package:interview_loop/domain/models/app_version.dart';
import 'package:interview_loop/domain/models/application.dart';
import 'package:interview_loop/domain/models/application_input.dart';
import 'package:interview_loop/domain/models/application_query.dart';
import 'package:interview_loop/domain/models/auth.dart';
import 'package:interview_loop/domain/models/category.dart';
import 'package:interview_loop/domain/models/interview.dart';
import 'package:interview_loop/domain/models/question.dart';
import 'package:interview_loop/domain/models/repeated_question.dart';
import 'package:interview_loop/domain/models/similar_group.dart';
import 'package:interview_loop/domain/models/similar_question.dart';
import 'package:interview_loop/domain/models/weakness_note.dart';
import 'package:interview_loop/utils/result.dart';

import 'models.dart';

typedef ListHandler = Future<Result<PagedList<Application>>> Function(
  ApplicationFilter filter,
  int page,
);

/// In-memory [ApplicationRepository]. Set the `*Error` fields to make a call
/// fail, or [listHandler] to control list responses (e.g. with a Completer).
class FakeApplicationRepository implements ApplicationRepository {
  FakeApplicationRepository({
    List<Application> applications = const [],
    this.pageSize = ApplicationRepository.pageSize,
  }) : _applications = [...applications];

  final List<Application> _applications;
  final int pageSize;

  /// Every list request, in order.
  final listCalls = <({ApplicationFilter filter, int page})>[];
  ListHandler? listHandler;
  Exception? listError;
  Exception? getError;
  Exception? createError;
  Exception? updateError;
  Exception? changeResultError;
  Exception? changeStageError;
  Exception? deleteError;

  /// Every create / update request, in order.
  final createCalls = <({ApplicationInput input, StageChange stage})>[];
  final updateCalls = <({int id, ApplicationInput input})>[];

  /// When set, create / update wait for this before answering.
  Completer<void>? saveGate;

  /// Result set on the stored application when a stage change answers 409
  /// (simulates a change made elsewhere).
  ApplicationResult? resultOnConflict;

  List<Application> get applications => List.unmodifiable(_applications);

  @override
  Future<Result<PagedList<Application>>> getApplications({
    required ApplicationFilter filter,
    required int page,
  }) async {
    listCalls.add((filter: filter, page: page));
    if (listHandler case final handler?) return handler(filter, page);
    if (listError case final error?) return Result.error(error);
    final matching = _applications
        .where(
          (a) =>
              (filter.result == null || a.result == filter.result) &&
              (filter.stageType == null || a.stageType == filter.stageType),
        )
        .toList();
    final start = page * pageSize;
    final items = matching.skip(start).take(pageSize).toList();
    return Result.ok(
      PagedList(
        items: items,
        page: page,
        totalElements: matching.length,
        hasNext: start + items.length < matching.length,
      ),
    );
  }

  @override
  Future<Result<Application>> getApplication(int id) async {
    if (getError case final error?) return Result.error(error);
    final found = _find(id);
    return found == null
        ? const Result.error(NotFoundException())
        : Result.ok(found);
  }

  @override
  Future<Result<Application>> createApplication(
    ApplicationInput input, {
    required StageChange stage,
  }) async {
    createCalls.add((input: input, stage: stage));
    if (saveGate case final gate?) await gate.future;
    if (createError case final error?) return Result.error(error);
    final id = _applications.fold(0, (max, a) => a.id > max ? a.id : max) + 1;
    final created = Application(
      id: id,
      companyName: input.companyName.trim(),
      position: input.position.trim(),
      source: input.source,
      jobPostingUrl: _trimToNull(input.jobPostingUrl),
      deadline: input.deadline,
      appliedAt: input.appliedAt,
      stageType: stage.stageType,
      stageName: _trimToNull(stage.stageName),
      result: ApplicationResult.inProgress,
      memo: _trimToNull(input.memo),
      createdAt: DateTime(2026, 12, 15, 9),
      updatedAt: DateTime(2026, 12, 15, 9),
    );
    _applications.insert(0, created);
    return Result.ok(created);
  }

  @override
  Future<Result<Application>> updateApplication(
    int id,
    ApplicationInput input,
  ) async {
    updateCalls.add((id: id, input: input));
    if (saveGate case final gate?) await gate.future;
    if (updateError case final error?) return Result.error(error);
    return _update(
      id,
      (a) => Application(
        id: a.id,
        companyName: input.companyName.trim(),
        position: input.position.trim(),
        source: input.source,
        jobPostingUrl: _trimToNull(input.jobPostingUrl),
        deadline: input.deadline,
        appliedAt: input.appliedAt,
        stageType: a.stageType,
        stageName: a.stageName,
        result: a.result,
        memo: _trimToNull(input.memo),
        createdAt: a.createdAt,
        updatedAt: a.updatedAt,
      ),
    );
  }

  @override
  Future<Result<Application>> changeResult(
    int id,
    ApplicationResult result,
  ) async {
    if (changeResultError case final error?) return Result.error(error);
    return _update(id, (a) => copyApplication(a, result: result));
  }

  @override
  Future<Result<Application>> changeStage(int id, StageChange change) async {
    if (changeStageError case final error?) {
      if (error is ConflictException && resultOnConflict != null) {
        _update(id, (a) => copyApplication(a, result: resultOnConflict));
      }
      return Result.error(error);
    }
    final name = change.stageName?.trim();
    return _update(
      id,
      (a) => copyApplication(
        a,
        stageType: change.stageType,
        stageName: name,
        clearStageName: name == null || name.isEmpty,
      ),
    );
  }

  @override
  Future<Result<void>> deleteApplication(int id) async {
    if (deleteError case final error?) return Result.error(error);
    final before = _applications.length;
    _applications.removeWhere((a) => a.id == id);
    return before == _applications.length
        ? const Result.error(NotFoundException())
        : const Result.ok(null);
  }

  Application? _find(int id) =>
      _applications.where((a) => a.id == id).firstOrNull;

  Result<Application> _update(int id, Application Function(Application) f) {
    final index = _applications.indexWhere((a) => a.id == id);
    if (index < 0) return const Result.error(NotFoundException());
    final updated = f(_applications[index]);
    _applications[index] = updated;
    return Result.ok(updated);
  }
}

/// In-memory [InterviewRepository].
class FakeInterviewRepository implements InterviewRepository {
  FakeInterviewRepository({List<Interview> interviews = const []})
    : _interviews = [...interviews];

  final List<Interview> _interviews;
  Exception? error;
  Exception? getError;
  Exception? createError;
  Exception? updateError;
  Exception? deleteError;

  /// When set, calls wait for this before answering.
  Completer<void>? gate;

  /// When set, create / update / delete wait for this before answering.
  Completer<void>? saveGate;

  /// Every create / update request, in order.
  final saveCalls =
      <({int applicationId, int? interviewId, InterviewInput input})>[];

  List<Interview> get interviews => List.unmodifiable(_interviews);

  @override
  Future<Result<List<Interview>>> getInterviews(int applicationId) async {
    if (gate case final gate?) await gate.future;
    if (error case final error?) return Result.error(error);
    final list =
        _interviews.where((i) => i.applicationId == applicationId).toList()
          ..sort((a, b) => a.interviewedAt.compareTo(b.interviewedAt));
    return Result.ok(list);
  }

  @override
  Future<Result<Interview>> getInterview(
    int applicationId,
    int interviewId,
  ) async {
    if (gate case final gate?) await gate.future;
    if (getError case final error?) return Result.error(error);
    final found = _interviews
        .where((i) => i.id == interviewId && i.applicationId == applicationId)
        .firstOrNull;
    return found == null
        ? const Result.error(NotFoundException())
        : Result.ok(found);
  }

  @override
  Future<Result<Interview>> createInterview(
    int applicationId,
    InterviewInput input,
  ) async {
    saveCalls.add((
      applicationId: applicationId,
      interviewId: null,
      input: input,
    ));
    if (saveGate case final gate?) await gate.future;
    if (createError case final error?) return Result.error(error);
    final id = _interviews.fold(0, (max, i) => i.id > max ? i.id : max) + 1;
    final created = _fromInput(id, applicationId, input);
    _interviews.add(created);
    return Result.ok(created);
  }

  @override
  Future<Result<Interview>> updateInterview(
    int applicationId,
    int interviewId,
    InterviewInput input,
  ) async {
    saveCalls.add((
      applicationId: applicationId,
      interviewId: interviewId,
      input: input,
    ));
    if (saveGate case final gate?) await gate.future;
    if (updateError case final error?) return Result.error(error);
    final index = _interviews.indexWhere(
      (i) => i.id == interviewId && i.applicationId == applicationId,
    );
    if (index < 0) return const Result.error(NotFoundException());
    final updated = _fromInput(interviewId, applicationId, input);
    _interviews[index] = updated;
    return Result.ok(updated);
  }

  @override
  Future<Result<void>> deleteInterview(
    int applicationId,
    int interviewId,
  ) async {
    if (saveGate case final gate?) await gate.future;
    if (deleteError case final error?) return Result.error(error);
    final before = _interviews.length;
    _interviews.removeWhere(
      (i) => i.id == interviewId && i.applicationId == applicationId,
    );
    return before == _interviews.length
        ? const Result.error(NotFoundException())
        : const Result.ok(null);
  }

  static Interview _fromInput(
    int id,
    int applicationId,
    InterviewInput input,
  ) => Interview(
    id: id,
    applicationId: applicationId,
    round: input.round,
    format: input.format,
    interviewedAt: input.interviewedAt,
    review: _trimToNull(input.review),
  );
}

String? _trimToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

/// In-memory [QuestionRepository]. Categories are looked up in [categories]
/// so saved questions carry the right type and name.
class FakeQuestionRepository implements QuestionRepository {
  FakeQuestionRepository({
    List<Question> questions = const [],
    List<Category>? categories,
  }) : _questions = [...questions],
       categories = categories ?? testCategories();

  final List<Question> _questions;
  List<Category> categories;
  Exception? listError;
  Exception? getError;
  Exception? saveError;
  Exception? deleteError;

  /// When set, list / get wait for this before answering.
  Completer<void>? gate;

  /// When set, create / update / delete wait for this before answering.
  Completer<void>? saveGate;

  final saveCalls =
      <({int? interviewId, int? questionId, QuestionInput input})>[];
  final getCalls = <int>[];

  List<Question> get questions => List.unmodifiable(_questions);

  @override
  Future<Result<List<Question>>> getQuestions(int interviewId) async {
    if (gate case final gate?) await gate.future;
    if (listError case final error?) return Result.error(error);
    return Result.ok(
      _questions.where((q) => q.interviewId == interviewId).toList()
        ..sort((a, b) => a.id.compareTo(b.id)),
    );
  }

  @override
  Future<Result<Question>> getQuestion(int id) async {
    getCalls.add(id);
    if (gate case final gate?) await gate.future;
    if (getError case final error?) return Result.error(error);
    final found = _questions.where((q) => q.id == id).firstOrNull;
    return found == null
        ? const Result.error(NotFoundException())
        : Result.ok(found);
  }

  @override
  Future<Result<Question>> createQuestion(
    int interviewId,
    QuestionInput input,
  ) async {
    saveCalls.add((interviewId: interviewId, questionId: null, input: input));
    if (saveGate case final gate?) await gate.future;
    if (saveError case final error?) return Result.error(error);
    final id = _questions.fold(0, (max, q) => q.id > max ? q.id : max) + 1;
    final created = _fromInput(id, interviewId, input);
    if (created == null) return const Result.error(NotFoundException());
    _questions.add(created);
    return Result.ok(created);
  }

  @override
  Future<Result<Question>> updateQuestion(int id, QuestionInput input) async {
    saveCalls.add((interviewId: null, questionId: id, input: input));
    if (saveGate case final gate?) await gate.future;
    if (saveError case final error?) return Result.error(error);
    final index = _questions.indexWhere((q) => q.id == id);
    if (index < 0) return const Result.error(NotFoundException());
    final updated = _fromInput(id, _questions[index].interviewId, input);
    if (updated == null) return const Result.error(NotFoundException());
    _questions[index] = updated;
    return Result.ok(updated);
  }

  @override
  Future<Result<void>> deleteQuestion(int id) async {
    if (saveGate case final gate?) await gate.future;
    if (deleteError case final error?) return Result.error(error);
    final before = _questions.length;
    _questions.removeWhere((q) => q.id == id);
    return before == _questions.length
        ? const Result.error(NotFoundException())
        : const Result.ok(null);
  }

  Question? _fromInput(int id, int interviewId, QuestionInput input) {
    final category = categories
        .where((c) => c.id == input.categoryId)
        .firstOrNull;
    if (category == null) return null;
    return Question(
      id: id,
      interviewId: interviewId,
      questionType: category.type,
      categoryId: category.id,
      categoryName: category.name,
      content: input.content.trim(),
      answer: _trimToNull(input.answer),
      rating: input.rating,
    );
  }
}

/// In-memory [CategoryRepository] with the server's duplicate rule (same
/// type, trimmed exact name → 409).
class FakeCategoryRepository implements CategoryRepository {
  FakeCategoryRepository({List<Category>? categories})
    : _categories = [...(categories ?? testCategories())];

  final List<Category> _categories;
  Exception? listError;
  Exception? createError;
  Exception? renameError;
  Exception? deleteError;

  /// Ids of categories that questions use (DELETE answers 409).
  Set<int> inUse = {};

  /// When set, rename / delete wait for this before answering.
  Completer<void>? saveGate;

  /// When set, [getCategories] waits for this.
  Completer<void>? gate;

  int listCalls = 0;
  final createCalls = <({QuestionType type, String name})>[];
  final renameCalls = <({int id, String name})>[];
  final deleteCalls = <int>[];

  List<Category> get categories => List.unmodifiable(_categories);

  /// Simulates a category created on another device.
  void addElsewhere(Category category) => _categories.add(category);

  /// Simulates a category deleted elsewhere.
  void removeElsewhere(int id) => _categories.removeWhere((c) => c.id == id);

  @override
  Future<Result<List<Category>>> getCategories() async {
    listCalls++;
    if (gate case final gate?) await gate.future;
    if (listError case final error?) return Result.error(error);
    return Result.ok([..._categories]);
  }

  @override
  Future<Result<Category>> createCategory(
    QuestionType type,
    String name,
  ) async {
    createCalls.add((type: type, name: name));
    if (createError case final error?) return Result.error(error);
    final trimmed = name.trim();
    if (_categories.any((c) => c.type == type && c.name == trimmed)) {
      return const Result.error(ConflictException());
    }
    final id = _categories.fold(0, (max, c) => c.id > max ? c.id : max) + 1;
    final created = Category(id: id, type: type, name: trimmed, builtIn: false);
    _categories.add(created);
    return Result.ok(created);
  }

  /// Server rules: built-in → 409, duplicate in type → 409, missing → 404.
  @override
  Future<Result<Category>> renameCategory(int id, String name) async {
    renameCalls.add((id: id, name: name));
    if (saveGate case final gate?) await gate.future;
    if (renameError case final error?) return Result.error(error);
    final index = _categories.indexWhere((c) => c.id == id);
    if (index < 0) return const Result.error(NotFoundException());
    final current = _categories[index];
    final trimmed = name.trim();
    if (current.builtIn ||
        _categories.any(
          (c) => c.id != id && c.type == current.type && c.name == trimmed,
        )) {
      return const Result.error(ConflictException());
    }
    final renamed = Category(
      id: id,
      type: current.type,
      name: trimmed,
      builtIn: false,
    );
    _categories[index] = renamed;
    return Result.ok(renamed);
  }

  /// Server rules: built-in or in use → 409, missing → 404.
  @override
  Future<Result<void>> deleteCategory(int id) async {
    deleteCalls.add(id);
    if (saveGate case final gate?) await gate.future;
    if (deleteError case final error?) return Result.error(error);
    final index = _categories.indexWhere((c) => c.id == id);
    if (index < 0) return const Result.error(NotFoundException());
    if (_categories[index].builtIn || inUse.contains(id)) {
      return const Result.error(ConflictException());
    }
    _categories.removeAt(index);
    return const Result.ok(null);
  }
}

/// [RepeatedQuestionRepository] answering from fixed data.
class FakeRepeatedQuestionRepository implements RepeatedQuestionRepository {
  FakeRepeatedQuestionRepository({
    this.repeated = const [],
    Map<int, List<CategoryQuestion>>? byCategory,
  }) : byCategory = byCategory ?? {};

  List<RepeatedCategory> repeated;
  Map<int, List<CategoryQuestion>> byCategory;
  Exception? listError;
  Exception? detailError;

  /// When set, calls wait for this before answering.
  Completer<void>? gate;

  final listCalls = <QuestionType?>[];

  /// `minCount` of every list request, in order.
  final minCountCalls = <int>[];
  final detailCalls = <int>[];

  /// Answers like the server since commit e5a4544: `minCount` counts
  /// distinct companies.
  @override
  Future<Result<List<RepeatedCategory>>> getRepeatedCategories({
    QuestionType? type,
    int minCount = RepeatedQuestionRepository.defaultMinCount,
  }) async {
    listCalls.add(type);
    minCountCalls.add(minCount);
    if (gate case final gate?) await gate.future;
    if (listError case final error?) return Result.error(error);
    return Result.ok(
      repeated
          .where(
            (r) =>
                (type == null || r.questionType == type) &&
                r.companyCount >= minCount,
          )
          .toList(),
    );
  }

  @override
  Future<Result<List<CategoryQuestion>>> getCategoryQuestions(
    int categoryId,
  ) async {
    detailCalls.add(categoryId);
    if (gate case final gate?) await gate.future;
    if (detailError case final error?) return Result.error(error);
    final items = byCategory[categoryId];
    return items == null
        ? const Result.error(NotFoundException())
        : Result.ok(items);
  }
}

/// [SimilarQuestionRepository] answering from [byQuestion] (missing = READY
/// with no items). Queue answers in [responses] to change them per call
/// (e.g. PENDING then READY); the last one repeats.
///
/// Groups: [groups] for the list, [groupDetails] for the detail (missing =
/// 404, like a stale group id).
class FakeSimilarQuestionRepository implements SimilarQuestionRepository {
  FakeSimilarQuestionRepository({
    Map<int, SimilarQuestions>? byQuestion,
    List<Result<SimilarQuestions>>? responses,
    this.groups = const [],
    Map<int, SimilarGroupDetail>? groupDetails,
  }) : byQuestion = byQuestion ?? {},
       responses = responses ?? [],
       groupDetails = groupDetails ?? {};

  List<SimilarGroup> groups;
  Map<int, SimilarGroupDetail> groupDetails;
  Exception? groupsError;
  Exception? groupDetailError;

  /// When set, group calls wait for this before answering.
  Completer<void>? groupsGate;

  /// Number of `GET /similar-groups` requests.
  int groupsCalls = 0;

  /// Group id of every detail request, in order.
  final groupDetailCalls = <int>[];

  @override
  Future<Result<List<SimilarGroup>>> getSimilarGroups() async {
    groupsCalls++;
    if (groupsGate case final gate?) await gate.future;
    if (groupsError case final error?) return Result.error(error);
    return Result.ok(groups);
  }

  @override
  Future<Result<SimilarGroupDetail>> getSimilarGroup(int groupId) async {
    groupDetailCalls.add(groupId);
    if (groupsGate case final gate?) await gate.future;
    if (groupDetailError case final error?) return Result.error(error);
    final detail = groupDetails[groupId];
    return detail == null
        ? const Result.error(NotFoundException())
        : Result.ok(detail);
  }

  Map<int, SimilarQuestions> byQuestion;

  /// Answers in order for every question; overrides [byQuestion].
  List<Result<SimilarQuestions>> responses;
  Exception? error;

  /// When set, calls wait for this before answering.
  Completer<void>? gate;

  /// Question id of every request, in order.
  final calls = <int>[];

  @override
  Future<Result<SimilarQuestions>> getSimilarQuestions(int questionId) async {
    calls.add(questionId);
    if (gate case final gate?) await gate.future;
    if (error case final error?) return Result.error(error);
    if (responses.isNotEmpty) {
      return responses.length == 1 ? responses.first : responses.removeAt(0);
    }
    return Result.ok(byQuestion[questionId] ?? const SimilarQuestions.none());
  }
}

/// In-memory [WeaknessNoteRepository]. [notes] is what the server holds.
class FakeWeaknessNoteRepository implements WeaknessNoteRepository {
  FakeWeaknessNoteRepository({List<WeaknessNote> notes = const []})
    : notes = [...notes];

  List<WeaknessNote> notes;
  Exception? listError;
  Exception? prepareError;
  int listCalls = 0;

  /// Every status change request, in order.
  final prepareCalls = <(int id, bool prepared)>[];

  /// When set, list calls take their answer first and then wait for this
  /// (so the answer can be out of date when it arrives).
  Completer<void>? listGate;

  /// Answers status changes one by one when set; the change is stored only
  /// for an `Ok`.
  Future<Result<void>> Function(int id, bool prepared)? prepareHandler;

  @override
  Future<Result<List<WeaknessNote>>> getWeaknessNotes() async {
    listCalls++;
    final answer = switch (listError) {
      final error? => Result<List<WeaknessNote>>.error(error),
      null => Result.ok([...notes]),
    };
    if (listGate case final gate?) await gate.future;
    return answer;
  }

  @override
  Future<Result<void>> setPrepared(
    int questionId, {
    required bool prepared,
  }) async {
    prepareCalls.add((questionId, prepared));
    if (prepareHandler case final handler?) {
      final result = await handler(questionId, prepared);
      if (result is Error) return result;
    }
    if (prepareError case final error?) return Result.error(error);
    if (!notes.any((n) => n.question.questionId == questionId)) {
      return const Result.error(NotFoundException());
    }
    notes = [
      for (final note in notes)
        note.question.questionId == questionId
            ? note.withPrepared(prepared)
            : note,
    ];
    return const Result.ok(null);
  }
}

/// [AppInfoRepository] answering [version], or [error] when set.
class FakeAppInfoRepository implements AppInfoRepository {
  FakeAppInfoRepository({
    this.version = const AppVersion(version: '0.1.0', buildNumber: '3'),
  });

  AppVersion version;
  Exception? error;

  /// When set, calls wait for this before answering.
  Completer<void>? gate;

  @override
  Future<Result<AppVersion>> getAppVersion() async {
    if (gate case final gate?) await gate.future;
    if (error case final error?) return Result.error(error);
    return Result.ok(version);
  }
}

/// [AuthRepository] that starts signed out. Set the `*Error` fields to make a
/// call fail, or [gate] to hold every call.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    AuthState initial = const AuthState.signedOut(SignOutReason.none),
    this.savedEmail,
  }) : state = ValueNotifier(initial);

  @override
  final ValueNotifier<AuthState> state;

  @override
  String? savedEmail;

  /// What [restore] changes the state to, when set.
  AuthState? restored;

  Account account = const Account(id: 1, email: 'user@example.com');
  Exception? signUpError;
  Exception? loginError;
  Exception? getAccountError;
  Exception? deleteAccountError;
  Completer<void>? gate;

  /// Every login and sign-up request, in order.
  final credentials = <({String email, String password})>[];
  int restoreCalls = 0;
  int getAccountCalls = 0;
  int deleteCalls = 0;
  int logoutCalls = 0;

  @override
  Future<AuthState> restore() async {
    restoreCalls++;
    await gate?.future;
    return state.value = restored ?? state.value;
  }

  @override
  Future<Result<void>> signUp({
    required String email,
    required String password,
  }) async {
    credentials.add((email: email, password: password));
    return _finish(signUpError, const AuthState.signedIn(newAccount: true));
  }

  @override
  Future<Result<void>> login({
    required String email,
    required String password,
  }) async {
    credentials.add((email: email, password: password));
    return _finish(loginError, const AuthState.signedIn());
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    savedEmail = null;
    state.value = const AuthState.signedOut(SignOutReason.none);
  }

  @override
  Future<Result<Account>> getAccount() async {
    getAccountCalls++;
    await gate?.future;
    return switch (getAccountError) {
      final error? => Result.error(error),
      null => Result.ok(account),
    };
  }

  @override
  Future<Result<void>> deleteAccount() async {
    deleteCalls++;
    return _finish(
      deleteAccountError,
      const AuthState.signedOut(SignOutReason.accountDeleted),
    );
  }

  Future<Result<void>> _finish(Exception? error, AuthState next) async {
    await gate?.future;
    if (error != null) return Result.error(error);
    state.value = next;
    return const Result.ok(null);
  }
}

/// Dependencies over fakes; unspecified repositories are empty fakes.
AppDependencies testDependencies({
  AuthRepository? auth,
  ApplicationRepository? applications,
  InterviewRepository? interviews,
  QuestionRepository? questions,
  CategoryRepository? categories,
  RepeatedQuestionRepository? repeated,
  SimilarQuestionRepository? similar,
  WeaknessNoteRepository? weakness,
  AppInfoRepository? appInfo,
}) => AppDependencies(
  authRepository: auth ?? FakeAuthRepository(),
  applicationRepository: applications ?? FakeApplicationRepository(),
  interviewRepository: interviews ?? FakeInterviewRepository(),
  questionRepository: questions ?? FakeQuestionRepository(),
  categoryRepository: categories ?? FakeCategoryRepository(),
  repeatedQuestionRepository: repeated ?? FakeRepeatedQuestionRepository(),
  similarQuestionRepository: similar ?? FakeSimilarQuestionRepository(),
  weaknessNoteRepository: weakness ?? FakeWeaknessNoteRepository(),
  appInfoRepository: appInfo ?? FakeAppInfoRepository(),
);
