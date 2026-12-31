import '../../../domain/models/weakness_note.dart';
import '../../../utils/result.dart';

/// Source of truth for 약점 노트: the questions rated 1–2 and their prep
/// status.
abstract class WeaknessNoteRepository {
  /// Every item. The server decides which questions belong here; counts,
  /// filtering and sorting are up to the caller.
  Future<Result<List<WeaknessNote>>> getWeaknessNotes();

  /// Marks a question 준비 완료 or 준비 전. Idempotent.
  /// `NotFoundException` when the question was deleted.
  Future<Result<void>> setPrepared(int questionId, {required bool prepared});
}
