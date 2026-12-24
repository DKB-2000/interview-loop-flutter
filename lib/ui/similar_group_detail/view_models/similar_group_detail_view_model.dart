import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/similar_question/similar_question_repository.dart';
import '../../../domain/models/app_exception.dart';
import '../../../domain/models/similar_group.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// View model for the similar-question group detail
/// (`/similar-groups/:groupId`, handoff 16 C).
///
/// [initialGroup] (11's card) renders the summary before the members load;
/// the response's `group` replaces it.
class SimilarGroupDetailViewModel extends ChangeNotifier {
  SimilarGroupDetailViewModel({
    required this.groupId,
    required this._repository,
    SimilarGroup? initialGroup,
  }) : _group = initialGroup {
    load = Command0(_load);
  }

  final int groupId;
  final SimilarQuestionRepository _repository;

  /// `GET /similar-groups/{groupId}`.
  late final Command0<void> load;

  SimilarGroup? _group;
  List<SimilarGroupMember> _members = const [];
  bool _loaded = false;
  bool _notFound = false;
  bool _changed = false;
  bool _disposed = false;

  /// From 11's card at first, then from the response. `null` while unknown.
  SimilarGroup? get group => _group;

  /// Newest interview first (API order; never re-sorted).
  UnmodifiableListView<SimilarGroupMember> get members =>
      UnmodifiableListView(_members);

  bool get loaded => _loaded;

  /// The group id is stale: groups are recomputed on every request.
  bool get isNotFound => _notFound;

  /// Whether a question changed in 09 (11 refetches).
  bool get changed => _changed;

  /// After 09 reported a change: refetch (the group may be gone now).
  Future<void> refreshAfterChange() async {
    _changed = true;
    await load.execute();
  }

  Future<Result<void>> _load() async {
    final result = await _repository.getSimilarGroup(groupId);
    switch (result) {
      case Ok(:final value):
        _group = value.group;
        _members = value.members;
        _loaded = true;
        _notFound = false;
        _notify();
        return const Result.ok(null);
      case Error(:final error):
        if (error is NotFoundException) _notFound = true;
        _notify();
        return Result.error(error);
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    load.dispose();
    super.dispose();
  }
}
