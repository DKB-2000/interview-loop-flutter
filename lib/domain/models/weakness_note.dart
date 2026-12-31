import 'repeated_question.dart';

/// One question on 13 약점 노트 (`GET /weakness-notes`): 12's item plus the
/// repeat count and the prep status. One item per recorded question, not per
/// similar group.
class WeaknessNote {
  const WeaknessNote({
    required this.question,
    required this.companyCount,
    required this.prepared,
  });

  /// The question with its interview and company.
  final CategoryQuestion question;

  /// Distinct companies in the question's similar group; 1 without a group.
  final int companyCount;

  /// Whether the user marked it 준비 완료.
  final bool prepared;

  /// Asked at 2+ companies (shows the repeat badge).
  bool get isRepeated => companyCount >= 2;

  WeaknessNote withPrepared(bool prepared) => prepared == this.prepared
      ? this
      : WeaknessNote(
          question: question,
          companyCount: companyCount,
          prepared: prepared,
        );
}
