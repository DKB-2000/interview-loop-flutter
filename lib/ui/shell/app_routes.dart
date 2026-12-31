import 'package:material_ui/material_ui.dart';

import '../../config/dependencies.dart';
import '../../domain/models/application.dart';
import '../../domain/models/interview.dart';
import '../../domain/models/interview_context.dart';
import '../../domain/models/question.dart';
import '../../domain/models/repeated_question.dart';
import '../../domain/models/similar_group.dart';
import '../../domain/models/similar_question.dart';
import '../../domain/models/weakness_note.dart';
import '../../l10n/app_localizations.dart';
import '../application_detail/view_models/application_detail_view_model.dart';
import '../application_detail/widgets/application_detail_screen.dart';
import '../application_form/view_models/application_form_view_model.dart';
import '../application_form/widgets/application_form_screen.dart';
import '../auth/view_models/sign_up_view_model.dart';
import '../auth/widgets/sign_up_screen.dart';
import '../core/forms/form_outcome.dart';
import '../core/widgets/view_model_scope.dart';
import '../interview_detail/view_models/interview_detail_view_model.dart';
import '../interview_detail/widgets/interview_detail_screen.dart';
import '../interview_form/view_models/interview_form_view_model.dart';
import '../interview_form/widgets/interview_form_screen.dart';
import '../question_detail/view_models/question_detail_view_model.dart';
import '../question_detail/widgets/question_detail_screen.dart';
import '../question_form/view_models/question_form_view_model.dart';
import '../question_form/widgets/question_form_screen.dart';
import '../repeated_question_detail/view_models/repeated_question_detail_view_model.dart';
import '../repeated_question_detail/widgets/repeated_question_detail_screen.dart';
import '../settings/view_models/delete_account_view_model.dart';
import '../settings/widgets/delete_account_screen.dart';
import '../settings/widgets/licenses_screen.dart';
import '../similar_group_detail/view_models/similar_group_detail_view_model.dart';
import '../similar_group_detail/widgets/similar_group_detail_screen.dart';

/// Builds and pushes the screens that sit over the shell (05–10, 12, the
/// similar-question group detail, 회원 탈퇴 and the licenses page) or over the
/// login screen (회원가입),
/// creating their view models from [dependencies].
///
/// Detail screens use a regular page route; forms use full-screen dialog
/// routes (decisions.md #19).
class AppRoutes {
  const AppRoutes({required this.dependencies});

  final AppDependencies dependencies;

  /// Opens screen 05.
  Future<ApplicationDetailOutcome?> openApplication(
    BuildContext context,
    int id,
  ) => Navigator.of(context).push(_applicationDetailRoute(id));

  /// Opens form 06 in create mode. After saving, the form is replaced by the
  /// new application's detail screen (handoff 05 "Entry"), and this
  /// completes when that screen closes. `null` when the form was cancelled.
  Future<ApplicationDetailOutcome?> createApplication(
    BuildContext context,
  ) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final created = AppLocalizations.of(context).applicationCreated;
    Future<ApplicationDetailOutcome?>? detailClosed;

    await navigator.push<Object?>(
      MaterialPageRoute<Object?>(
        fullscreenDialog: true,
        builder: (context) => ViewModelScope<ApplicationFormViewModel>(
          create: () => ApplicationFormViewModel(
            applicationRepository: dependencies.applicationRepository,
          ),
          builder: (context, viewModel) => ApplicationFormScreen(
            viewModel: viewModel,
            onSaved: (application) {
              final route = _applicationDetailRoute(application.id);
              detailClosed = route.popped;
              navigator.pushReplacement(route, result: application);
              messenger
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(created)));
            },
          ),
        ),
      ),
    );

    final closed = detailClosed;
    if (closed == null) return null; // Cancelled.
    // A plain back from an unchanged detail screen pops with `null`.
    return await closed ?? ApplicationDetailOutcome.unchanged;
  }

  /// Opens form 06 in edit mode for [application].
  Future<FormOutcome<Application>?> editApplication(
    BuildContext context,
    Application application,
  ) {
    return Navigator.of(context).push(
      MaterialPageRoute<FormOutcome<Application>>(
        fullscreenDialog: true,
        builder: (context) => ViewModelScope<ApplicationFormViewModel>(
          create: () => ApplicationFormViewModel(
            applicationRepository: dependencies.applicationRepository,
            initial: application,
          ),
          builder: (context, viewModel) => ApplicationFormScreen(
            viewModel: viewModel,
            onSaved: (saved) =>
                Navigator.of(context).pop(FormSaved<Application>(saved)),
          ),
        ),
      ),
    );
  }

  /// Opens form 08 in edit mode for [interview]. The application's other
  /// interviews are fetched in the background for the same-round notice
  /// (handoff 08 API gap 1).
  Future<FormOutcome<Interview>?> openInterviewForm(
    BuildContext context, {
    required int applicationId,
    required Interview interview,
    String? companyName,
    String? position,
    bool focusReview = false,
  }) {
    return Navigator.of(context).push(
      _interviewFormRoute(
        applicationId: applicationId,
        interview: interview,
        companyName: companyName,
        position: position,
        focusReview: focusReview,
      ),
    );
  }

  /// Opens form 08 in create mode. After saving, the form is replaced by the
  /// new interview's detail screen 07 (handoff 07 "Entry"), and this
  /// completes when 07 closes. `null` when the form was cancelled;
  /// [InterviewDetailOutcome.changed] also when the application was gone.
  ///
  /// [existingInterviews] (05's loaded list, or `null` when it is not
  /// available) gives the suggested round and the same-round notice.
  Future<InterviewDetailOutcome?> createInterview(
    BuildContext context, {
    required int applicationId,
    required List<Interview>? existingInterviews,
    String? companyName,
    String? position,
  }) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final created = AppLocalizations.of(context).interviewCreated;
    Future<InterviewDetailOutcome?>? detailClosed;

    final route = _interviewFormRoute(
      applicationId: applicationId,
      existingInterviews: existingInterviews,
      companyName: companyName,
      position: position,
      onCreated: (interview) {
        final detail = _interviewDetailRoute(
          applicationId: applicationId,
          interviewId: interview.id,
          companyName: companyName,
          position: position,
          preloaded: interview,
        );
        detailClosed = detail.popped;
        navigator.pushReplacement(detail, result: FormSaved(interview));
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(created)));
      },
    );
    final outcome = await navigator.push(route);

    final closed = detailClosed;
    if (closed == null) {
      return outcome is FormTargetMissing
          ? InterviewDetailOutcome.changed
          : null;
    }
    // A brand-new interview changed 05 even if 07 pops unchanged.
    final result = await closed;
    return result == InterviewDetailOutcome.deleted
        ? InterviewDetailOutcome.deleted
        : InterviewDetailOutcome.changed;
  }

  /// Opens screen 07.
  Future<InterviewDetailOutcome?> openInterview(
    BuildContext context, {
    required int applicationId,
    required int interviewId,
    String? companyName,
    String? position,
    Interview? preloaded,
  }) => Navigator.of(context).push(
    _interviewDetailRoute(
      applicationId: applicationId,
      interviewId: interviewId,
      companyName: companyName,
      position: position,
      preloaded: preloaded,
    ),
  );

  /// Opens screen 09. Completes with `true` when the question was edited or
  /// deleted.
  Future<bool> openQuestion(
    BuildContext context, {
    required int questionId,
    required InterviewContext interviewContext,
    List<Question> sequence = const [],
    Question? preloaded,
    int? fromCategoryId,
  }) async {
    final changed = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (context) => ViewModelScope<QuestionDetailViewModel>(
          create: () {
            final viewModel = QuestionDetailViewModel(
              questionId: questionId,
              interviewContext: interviewContext,
              questionRepository: dependencies.questionRepository,
              repeatedQuestionRepository:
                  dependencies.repeatedQuestionRepository,
              similarQuestionRepository: dependencies.similarQuestionRepository,
              sequence: sequence,
              preloaded: preloaded,
              fromCategoryId: fromCategoryId,
            );
            viewModel.start().ignore();
            return viewModel;
          },
          builder: (context, viewModel) => QuestionDetailScreen(
            viewModel: viewModel,
            onEditQuestion:
                (question, interviewContext, {required focusAnswer}) =>
                    openQuestionForm(
                      context,
                      interviewContext: interviewContext,
                      question: question,
                      focusAnswer: focusAnswer,
                    ),
            onOpenCategory: (question) => openRepeatedCategory(
              context,
              categoryId: question.categoryId,
              categoryName: question.categoryName,
              questionType: question.questionType,
            ),
            onOpenSimilar: (item) => openSimilarQuestion(context, item),
          ),
        ),
      ),
    );
    return changed ?? false;
  }

  /// Opens screen 09 for a similar-question candidate: no pager, format
  /// unknown, as from 12 (handoff 16 "Route & entry").
  Future<bool> openSimilarQuestion(
    BuildContext context,
    SimilarQuestion item,
  ) => openQuestion(
    context,
    questionId: item.questionId,
    interviewContext: InterviewContext(
      applicationId: item.applicationId,
      interviewId: item.interviewId,
      companyName: item.companyName,
      round: item.round,
      interviewedAt: item.interviewedAt,
    ),
  );

  /// Opens screen 09 for a 약점 노트 item: no pager, format unknown, as from
  /// 12.
  Future<bool> openWeaknessNote(BuildContext context, WeaknessNote note) =>
      openQuestion(
        context,
        questionId: note.question.questionId,
        interviewContext: InterviewContext(
          applicationId: note.question.applicationId,
          interviewId: note.question.interviewId,
          companyName: note.question.companyName,
          round: note.question.round,
          interviewedAt: note.question.interviewedAt,
        ),
      );

  /// Opens form 10: edit when [question] is set, otherwise create in
  /// [interviewContext]'s interview.
  Future<FormOutcome<Question>?> openQuestionForm(
    BuildContext context, {
    required InterviewContext interviewContext,
    Question? question,
    bool focusAnswer = false,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<FormOutcome<Question>>(
        fullscreenDialog: true,
        builder: (context) => ViewModelScope<QuestionFormViewModel>(
          create: () {
            final viewModel = QuestionFormViewModel(
              questionRepository: dependencies.questionRepository,
              categoryRepository: dependencies.categoryRepository,
              interviewId: interviewContext.interviewId,
              initial: question,
            );
            viewModel.loadCategories.execute().ignore();
            return viewModel;
          },
          builder: (context, viewModel) => QuestionFormScreen(
            viewModel: viewModel,
            interviewContext: interviewContext,
            focusAnswer: focusAnswer,
            // 07 → 10 → 12 → 09 → 10 is accepted for v1 (decisions.md #48).
            onOpenCategoryQuestions: (category) => openRepeatedCategory(
              context,
              categoryId: category.id,
              categoryName: category.name,
              questionType: category.type,
            ),
          ),
        ),
      ),
    );
  }

  /// Opens screen 12. [summary] (from 11's card) renders the header before
  /// the list loads. Completes with `true` when something changed.
  Future<bool> openRepeatedCategory(
    BuildContext context, {
    required int categoryId,
    required String categoryName,
    required QuestionType questionType,
    CategorySummary? summary,
  }) async {
    final changed = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (context) => ViewModelScope<RepeatedQuestionDetailViewModel>(
          create: () {
            final viewModel = RepeatedQuestionDetailViewModel(
              categoryId: categoryId,
              categoryName: categoryName,
              questionType: questionType,
              repository: dependencies.repeatedQuestionRepository,
              initialSummary: summary,
            );
            viewModel.load.execute().ignore();
            return viewModel;
          },
          builder: (context, viewModel) => RepeatedQuestionDetailScreen(
            viewModel: viewModel,
            onOpenQuestion: (item) => openQuestion(
              context,
              questionId: item.questionId,
              interviewContext: InterviewContext(
                applicationId: item.applicationId,
                interviewId: item.interviewId,
                companyName: item.companyName,
                round: item.round,
                interviewedAt: item.interviewedAt,
              ),
              fromCategoryId: categoryId,
            ),
          ),
        ),
      ),
    );
    return changed ?? false;
  }

  /// Opens the similar-question group detail (`/similar-groups/:groupId`).
  /// [group] (11's card) renders the summary before the members load.
  /// Completes with `true` when something changed or the group was gone.
  Future<bool> openSimilarGroup(
    BuildContext context,
    SimilarGroup group,
  ) async {
    final changed = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (context) => ViewModelScope<SimilarGroupDetailViewModel>(
          create: () {
            final viewModel = SimilarGroupDetailViewModel(
              groupId: group.groupId,
              repository: dependencies.similarQuestionRepository,
              initialGroup: group,
            );
            viewModel.load.execute().ignore();
            return viewModel;
          },
          builder: (context, viewModel) => SimilarGroupDetailScreen(
            viewModel: viewModel,
            // No pager and no group link in 09 (handoff 16 Interactions).
            onOpenMember: (member) => openQuestion(
              context,
              questionId: member.question.questionId,
              interviewContext: InterviewContext(
                applicationId: member.question.applicationId,
                interviewId: member.question.interviewId,
                companyName: member.question.companyName,
                round: member.question.round,
                interviewedAt: member.question.interviewedAt,
              ),
            ),
          ),
        ),
      ),
    );
    return changed ?? false;
  }

  /// Opens the open-source licenses page (`/settings/licenses`, handoff 14
  /// frame 9) over the shell. [appVersion] is "{version} ({build})" for
  /// Flutter's license list, or `null` while unknown.
  Future<void> openLicenses(BuildContext context, {String? appVersion}) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => LicensesScreen(appVersion: appVersion),
      ),
    );
  }

  /// Opens 03 회원가입 over 02. Completes with an email when the user chose
  /// "이 이메일로 로그인".
  Future<String?> openSignUp(BuildContext context, {Uri? privacyPolicyUrl}) {
    return Navigator.of(context).push(
      MaterialPageRoute<String>(
        builder: (context) => ViewModelScope<SignUpViewModel>(
          create: () =>
              SignUpViewModel(authRepository: dependencies.authRepository),
          builder: (context, viewModel) => SignUpScreen(
            viewModel: viewModel,
            privacyPolicyUrl: privacyPolicyUrl,
          ),
        ),
      ),
    );
  }

  /// Opens 15 회원 탈퇴 over the shell.
  Future<void> openDeleteAccount(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ViewModelScope<DeleteAccountViewModel>(
          create: () => DeleteAccountViewModel(
            authRepository: dependencies.authRepository,
          ),
          builder: (context, viewModel) =>
              DeleteAccountScreen(viewModel: viewModel),
        ),
      ),
    );
  }

  MaterialPageRoute<FormOutcome<Interview>> _interviewFormRoute({
    required int applicationId,
    Interview? interview,
    List<Interview>? existingInterviews,
    String? companyName,
    String? position,
    bool focusReview = false,
    ValueChanged<Interview>? onCreated,
  }) {
    return MaterialPageRoute<FormOutcome<Interview>>(
      fullscreenDialog: true,
      builder: (context) => ViewModelScope<InterviewFormViewModel>(
        create: () {
          final viewModel = InterviewFormViewModel(
            interviewRepository: dependencies.interviewRepository,
            applicationId: applicationId,
            initial: interview,
            existingInterviews: existingInterviews,
          );
          if (interview != null) {
            viewModel.loadExistingInterviews.execute().ignore();
          }
          return viewModel;
        },
        builder: (context, viewModel) => InterviewFormScreen(
          viewModel: viewModel,
          companyName: companyName,
          position: position,
          focusReview: focusReview,
          onCreated: onCreated,
        ),
      ),
    );
  }

  MaterialPageRoute<InterviewDetailOutcome> _interviewDetailRoute({
    required int applicationId,
    required int interviewId,
    String? companyName,
    String? position,
    Interview? preloaded,
  }) {
    return MaterialPageRoute<InterviewDetailOutcome>(
      builder: (context) => ViewModelScope<InterviewDetailViewModel>(
        create: () {
          final viewModel = InterviewDetailViewModel(
            applicationId: applicationId,
            interviewId: interviewId,
            interviewRepository: dependencies.interviewRepository,
            questionRepository: dependencies.questionRepository,
            applicationRepository: dependencies.applicationRepository,
            companyName: companyName,
            position: position,
            preloaded: preloaded,
          );
          viewModel.loadAll().ignore();
          return viewModel;
        },
        builder: (context, viewModel) => InterviewDetailScreen(
          viewModel: viewModel,
          onEditInterview: (interview, {required focusReview}) =>
              openInterviewForm(
                context,
                applicationId: applicationId,
                interview: interview,
                companyName: viewModel.companyName,
                position: viewModel.position,
                focusReview: focusReview,
              ),
          onAddQuestion: (interviewContext) =>
              openQuestionForm(context, interviewContext: interviewContext),
          onOpenQuestion: (question, sequence, interviewContext) =>
              openQuestion(
                context,
                questionId: question.id,
                interviewContext: interviewContext,
                sequence: sequence,
                preloaded: question,
              ),
        ),
      ),
    );
  }

  MaterialPageRoute<ApplicationDetailOutcome> _applicationDetailRoute(int id) {
    return MaterialPageRoute<ApplicationDetailOutcome>(
      builder: (context) => ViewModelScope<ApplicationDetailViewModel>(
        create: () {
          final viewModel = ApplicationDetailViewModel(
            applicationId: id,
            applicationRepository: dependencies.applicationRepository,
            interviewRepository: dependencies.interviewRepository,
          );
          viewModel.loadAll().ignore();
          return viewModel;
        },
        builder: (context, viewModel) => ApplicationDetailScreen(
          viewModel: viewModel,
          onEditApplication: (application) =>
              editApplication(context, application),
          onCreateInterview: ({required existingInterviews}) => createInterview(
            context,
            applicationId: id,
            existingInterviews: existingInterviews,
            companyName: viewModel.application?.companyName,
            position: viewModel.application?.position,
          ),
          onOpenInterview: (interview) => openInterview(
            context,
            applicationId: id,
            interviewId: interview.id,
            companyName: viewModel.application?.companyName,
            position: viewModel.application?.position,
            preloaded: interview,
          ),
        ),
      ),
    );
  }
}
