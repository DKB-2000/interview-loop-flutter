import '../../../domain/models/category.dart';
import '../../../domain/models/question.dart';
import '../../../utils/result.dart';

/// Source of truth for question categories (소분류).
abstract class CategoryRepository {
  /// Every category of every type, in server order: 인성 → 직무 → 기타,
  /// built-in first, then creation order.
  Future<Result<List<Category>>> getCategories();

  /// Adds a user category. `ConflictException` when the name already exists
  /// within [type]; `ValidationException` with a `name` error on 400.
  Future<Result<Category>> createCategory(QuestionType type, String name);

  /// Renames a user category. `ConflictException` for a built-in category
  /// or a name that exists within its type (the API does not say which);
  /// `NotFoundException` when it was deleted; `ValidationException` with a
  /// `name` error on 400.
  Future<Result<Category>> renameCategory(int id, String name);

  /// Deletes a user category. `ConflictException` for a built-in category
  /// or one that a question uses; `NotFoundException` when it was already
  /// deleted.
  Future<Result<void>> deleteCategory(int id);
}
