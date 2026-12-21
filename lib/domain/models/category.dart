import 'question.dart';

/// Client-side limits for categories (backend `CategoryCreateRequest`).
abstract final class CategoryLimits {
  static const nameMax = 30;
}

/// A minor question category (소분류). Built-in ones are seeded by the
/// server; the others were added by users.
class Category {
  const Category({
    required this.id,
    required this.type,
    required this.name,
    required this.builtIn,
  });

  final int id;
  final QuestionType type;
  final String name;
  final bool builtIn;
}
