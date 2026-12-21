import 'application.dart';

/// Sort options offered by the list (backend `sort` query values).
enum ApplicationSort {
  createdAtDesc('createdAt,desc'),
  updatedAtDesc('updatedAt,desc'),
  deadlineAsc('deadline,asc'),
  companyNameAsc('companyName,asc');

  const ApplicationSort(this.apiValue);

  /// The backend's `sort` query value.
  final String apiValue;
}

/// Filter and sort for the application list. `null` filters mean 전체.
class ApplicationFilter {
  const ApplicationFilter({
    this.result,
    this.stageType,
    this.sort = ApplicationSort.createdAtDesc,
  });

  final ApplicationResult? result;
  final StageType? stageType;
  final ApplicationSort sort;

  /// Whether a result or stage filter is active (sort is not a filter).
  bool get hasFilter => result != null || stageType != null;

  /// Whether everything is at its default (no filters, default sort).
  bool get isDefault => !hasFilter && sort == ApplicationSort.createdAtDesc;

  ApplicationFilter withResult(ApplicationResult? result) =>
      ApplicationFilter(result: result, stageType: stageType, sort: sort);

  ApplicationFilter withStageType(StageType? stageType) =>
      ApplicationFilter(result: result, stageType: stageType, sort: sort);

  ApplicationFilter withSort(ApplicationSort sort) =>
      ApplicationFilter(result: result, stageType: stageType, sort: sort);

  @override
  bool operator ==(Object other) =>
      other is ApplicationFilter &&
      other.result == result &&
      other.stageType == stageType &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(result, stageType, sort);
}

/// One page of a paged list. [page] starts at 0.
class PagedList<T> {
  const PagedList({
    required this.items,
    required this.page,
    required this.totalElements,
    required this.hasNext,
  });

  final List<T> items;
  final int page;
  final int totalElements;
  final bool hasNext;
}

/// New stage for `PATCH /applications/{id}/stage`.
class StageChange {
  const StageChange({required this.stageType, this.stageName});

  final StageType stageType;

  /// Optional detail name; blank is sent as `null`.
  final String? stageName;
}
