import 'package:http/http.dart' as http;

import '../data/repositories/app_info/app_info_repository.dart';
import '../data/repositories/app_info/app_info_repository_platform.dart';
import '../data/repositories/application/application_repository.dart';
import '../data/repositories/application/application_repository_remote.dart';
import '../data/repositories/category/category_repository.dart';
import '../data/repositories/category/category_repository_remote.dart';
import '../data/repositories/interview/interview_repository.dart';
import '../data/repositories/interview/interview_repository_remote.dart';
import '../data/repositories/question/question_repository.dart';
import '../data/repositories/question/question_repository_remote.dart';
import '../data/repositories/repeated_question/repeated_question_repository.dart';
import '../data/repositories/repeated_question/repeated_question_repository_remote.dart';
import '../data/repositories/similar_question/similar_question_repository.dart';
import '../data/repositories/similar_question/similar_question_repository_remote.dart';
import '../data/services/api/api_client.dart';
import 'app_config.dart';

/// App-wide repositories, created once in `main` and passed down through
/// constructors (no service locator package needed for a handful of
/// repositories).
class AppDependencies {
  const AppDependencies({
    required this.applicationRepository,
    required this.interviewRepository,
    required this.questionRepository,
    required this.categoryRepository,
    required this.repeatedQuestionRepository,
    required this.similarQuestionRepository,
    required this.appInfoRepository,
  });

  /// Repositories backed by the REST API at [baseUrl].
  factory AppDependencies.remote({String baseUrl = apiBaseUrl}) {
    final apiClient = ApiClient(baseUrl: baseUrl, httpClient: http.Client());
    return AppDependencies(
      applicationRepository: ApplicationRepositoryRemote(apiClient: apiClient),
      interviewRepository: InterviewRepositoryRemote(apiClient: apiClient),
      questionRepository: QuestionRepositoryRemote(apiClient: apiClient),
      categoryRepository: CategoryRepositoryRemote(apiClient: apiClient),
      repeatedQuestionRepository: RepeatedQuestionRepositoryRemote(
        apiClient: apiClient,
      ),
      similarQuestionRepository: SimilarQuestionRepositoryRemote(
        apiClient: apiClient,
      ),
      appInfoRepository: AppInfoRepositoryPlatform(),
    );
  }

  final ApplicationRepository applicationRepository;
  final InterviewRepository interviewRepository;
  final QuestionRepository questionRepository;
  final CategoryRepository categoryRepository;
  final RepeatedQuestionRepository repeatedQuestionRepository;
  final SimilarQuestionRepository similarQuestionRepository;
  final AppInfoRepository appInfoRepository;
}
