import 'package:http/http.dart' as http;

import '../data/repositories/app_info/app_info_repository.dart';
import '../data/repositories/app_info/app_info_repository_platform.dart';
import '../data/repositories/application/application_repository.dart';
import '../data/repositories/application/application_repository_remote.dart';
import '../data/repositories/auth/auth_repository.dart';
import '../data/repositories/auth/auth_repository_remote.dart';
import '../data/repositories/auth/session_manager.dart';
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
import '../data/repositories/weakness_note/weakness_note_repository.dart';
import '../data/repositories/weakness_note/weakness_note_repository_remote.dart';
import '../data/services/api/api_client.dart';
import '../data/services/api/auth_api_client.dart';
import '../data/services/auth/token_storage_secure.dart';
import 'app_config.dart';

/// App-wide repositories, created once in `main` and passed down through
/// constructors (no service locator package needed for a handful of
/// repositories).
class AppDependencies {
  const AppDependencies({
    required this.authRepository,
    required this.applicationRepository,
    required this.interviewRepository,
    required this.questionRepository,
    required this.categoryRepository,
    required this.repeatedQuestionRepository,
    required this.similarQuestionRepository,
    required this.weaknessNoteRepository,
    required this.appInfoRepository,
  });

  /// Repositories backed by the REST API at [baseUrl]. Without [useSession],
  /// requests never carry a token, whatever is stored on the device.
  factory AppDependencies.remote({
    String baseUrl = apiBaseUrl,
    bool useSession = requireLogin,
  }) {
    final httpClient = http.Client();
    final authApiClient = AuthApiClient(
      baseUrl: baseUrl,
      httpClient: httpClient,
    );
    final sessionManager = SessionManager(
      authApiClient: authApiClient,
      tokenStorage: const TokenStorageSecure(),
    );
    final apiClient = ApiClient(
      baseUrl: baseUrl,
      httpClient: httpClient,
      accessTokens: useSession ? sessionManager : null,
    );
    return AppDependencies(
      authRepository: AuthRepositoryRemote(
        authApiClient: authApiClient,
        apiClient: apiClient,
        sessionManager: sessionManager,
      ),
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
      weaknessNoteRepository: WeaknessNoteRepositoryRemote(
        apiClient: apiClient,
      ),
      appInfoRepository: AppInfoRepositoryPlatform(),
    );
  }

  final AuthRepository authRepository;
  final ApplicationRepository applicationRepository;
  final InterviewRepository interviewRepository;
  final QuestionRepository questionRepository;
  final CategoryRepository categoryRepository;
  final RepeatedQuestionRepository repeatedQuestionRepository;
  final SimilarQuestionRepository similarQuestionRepository;
  final WeaknessNoteRepository weaknessNoteRepository;
  final AppInfoRepository appInfoRepository;
}
