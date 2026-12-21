import '../../../domain/models/application.dart';
import '../../../domain/models/application_query.dart';
import '../../../domain/models/interview.dart';
import '../../../domain/models/question.dart';
import '../../../l10n/app_localizations.dart';

// Korean display labels for backend enums. Labels live in the ARB file
// (project-context.md "Enums and suggested Korean display labels").

extension ApplicationSourceLabel on ApplicationSource {
  String label(AppLocalizations l10n) => switch (this) {
    ApplicationSource.wanted => l10n.sourceWanted,
    ApplicationSource.saramin => l10n.sourceSaramin,
    ApplicationSource.jobkorea => l10n.sourceJobkorea,
    ApplicationSource.jasoseol => l10n.sourceJasoseol,
    ApplicationSource.companySite => l10n.sourceCompanySite,
    ApplicationSource.headhunter => l10n.sourceHeadhunter,
    ApplicationSource.etc => l10n.sourceEtc,
  };
}

extension StageTypeLabel on StageType {
  String label(AppLocalizations l10n) => switch (this) {
    StageType.interested => l10n.stageInterested,
    StageType.applied => l10n.stageApplied,
    StageType.document => l10n.stageDocument,
    StageType.test => l10n.stageTest,
    StageType.assignment => l10n.stageAssignment,
    StageType.practicalInterview => l10n.stagePracticalInterview,
    StageType.executiveInterview => l10n.stageExecutiveInterview,
    StageType.internship => l10n.stageInternship,
    StageType.offer => l10n.stageOffer,
    StageType.other => l10n.stageOther,
  };
}

extension ApplicationResultLabel on ApplicationResult {
  String label(AppLocalizations l10n) => switch (this) {
    ApplicationResult.inProgress => l10n.resultInProgress,
    ApplicationResult.passed => l10n.resultPassed,
    ApplicationResult.rejected => l10n.resultRejected,
    ApplicationResult.withdrawn => l10n.resultWithdrawn,
  };
}

extension InterviewFormatLabel on InterviewFormat {
  String label(AppLocalizations l10n) => switch (this) {
    InterviewFormat.onsite => l10n.formatOnsite,
    InterviewFormat.video => l10n.formatVideo,
    InterviewFormat.phone => l10n.formatPhone,
  };
}

extension ApplicationSortLabel on ApplicationSort {
  String label(AppLocalizations l10n) => switch (this) {
    ApplicationSort.createdAtDesc => l10n.sortCreatedAtDesc,
    ApplicationSort.updatedAtDesc => l10n.sortUpdatedAtDesc,
    ApplicationSort.deadlineAsc => l10n.sortDeadlineAsc,
    ApplicationSort.companyNameAsc => l10n.sortCompanyNameAsc,
  };
}

/// "{stage label}" plus " · {stageName}" when the name is not blank.
String stageLine(AppLocalizations l10n, StageType stage, String? stageName) {
  final label = stage.label(l10n);
  return stageName == null ? label : '$label · $stageName';
}

extension QuestionTypeLabel on QuestionType {
  /// "인성 질문" / "직무 질문" / "기타 질문".
  String label(AppLocalizations l10n) => switch (this) {
    QuestionType.personality => l10n.questionTypePersonality,
    QuestionType.job => l10n.questionTypeJob,
    QuestionType.etc => l10n.questionTypeEtc,
  };

  /// "인성" / "직무" / "기타" (filter chips, scaled-up segments).
  String shortLabel(AppLocalizations l10n) => switch (this) {
    QuestionType.personality => l10n.questionTypeShortPersonality,
    QuestionType.job => l10n.questionTypeShortJob,
    QuestionType.etc => l10n.questionTypeShortEtc,
  };
}

/// Self-rating label: 1 매우 불만족 · 2 불만족 · 3 보통 · 4 만족 · 5 매우 만족.
String ratingLabel(AppLocalizations l10n, int rating) => switch (rating) {
  <= 1 => l10n.rating1,
  2 => l10n.rating2,
  3 => l10n.rating3,
  4 => l10n.rating4,
  _ => l10n.rating5,
};

/// "{대분류} › {소분류}", e.g. "직무 질문 › 문제 해결 사례".
String categoryPath(AppLocalizations l10n, QuestionType type, String name) =>
    l10n.categoryPath(type.label(l10n), name);
