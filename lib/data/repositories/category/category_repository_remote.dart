import '../../../domain/models/category.dart';
import '../../../domain/models/question.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/models/category_api_model.dart';
import '../mapping.dart';
import 'category_repository.dart';

/// [CategoryRepository] backed by the REST API.
class CategoryRepositoryRemote implements CategoryRepository {
  CategoryRepositoryRemote({required this._apiClient});

  final ApiClient _apiClient;

  @override
  Future<Result<List<Category>>> getCategories() async =>
      mapList(await _apiClient.getCategories(), toDomain);

  @override
  Future<Result<Category>> createCategory(
    QuestionType type,
    String name,
  ) async => mapOne(
    await _apiClient.postCategory(
      CategoryCreateRequestApiModel(type: type.apiValue, name: name.trim()),
    ),
    toDomain,
  );

  @override
  Future<Result<Category>> renameCategory(int id, String name) async => mapOne(
    await _apiClient.putCategory(
      id,
      CategoryUpdateRequestApiModel(name: name.trim()),
    ),
    toDomain,
  );

  @override
  Future<Result<void>> deleteCategory(int id) => _apiClient.deleteCategory(id);

  /// Maps the API model to the domain model.
  static Category toDomain(CategoryApiModel model) => Category(
    id: model.id,
    type: parseQuestionType(model.type),
    name: model.name,
    builtIn: model.builtIn,
  );
}
