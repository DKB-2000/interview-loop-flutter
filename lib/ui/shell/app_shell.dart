import 'package:material_ui/material_ui.dart';

import '../../config/dependencies.dart';
import '../../domain/models/repeated_question.dart';
import '../../l10n/app_localizations.dart';
import '../application_list/view_models/application_list_view_model.dart';
import '../application_list/widgets/application_list_screen.dart';
import '../core/widgets/view_model_scope.dart';
import '../repeated_questions/view_models/repeated_questions_view_model.dart';
import '../repeated_questions/widgets/repeated_questions_screen.dart';
import '../settings/view_models/settings_view_model.dart';
import '../settings/widgets/settings_screen.dart';
import '../weakness_note/view_models/weakness_note_view_model.dart';
import '../weakness_note/widgets/weakness_note_screen.dart';
import 'app_routes.dart';
import 'coming_soon_screen.dart';

/// Bottom navigation shell (handoff 04 "Navigation shell").
///
/// Tabs are kept alive in an [IndexedStack] so the application list keeps
/// its filters and scroll position. Detail screens are pushed on the root
/// navigator, over the shell, without the NavigationBar.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.dependencies,
    this.showAccount = false,
    this.showWeaknessNote = false,
    this.privacyPolicyUrl,
  });

  final AppDependencies dependencies;

  /// Whether 설정 has the 계정 section.
  final bool showAccount;

  /// Whether tab 3 is 약점 노트; otherwise it is a placeholder.
  final bool showWeaknessNote;
  final Uri? privacyPolicyUrl;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _repeatedTab = 1;
  static const _weaknessTab = 2;
  static const _settingsTab = 3;

  int _index = 0;
  late final _routes = AppRoutes(dependencies: widget.dependencies);

  /// Owned here (not by the tab) so the shell can refetch when the tab is
  /// re-selected; loads lazily on the first visit.
  late final _repeatedQuestions = RepeatedQuestionsViewModel(
    repository: widget.dependencies.repeatedQuestionRepository,
    similarRepository: widget.dependencies.similarQuestionRepository,
  );

  /// Owned here so that selecting the tab refetches the list; `null` while
  /// the tab is a placeholder.
  late final _weaknessNote = widget.showWeaknessNote
      ? WeaknessNoteViewModel(
          repository: widget.dependencies.weaknessNoteRepository,
        )
      : null;

  /// Owned here so that selecting the tab refetches the account.
  late final _settings = SettingsViewModel(
    appInfoRepository: widget.dependencies.appInfoRepository,
    authRepository: widget.showAccount
        ? widget.dependencies.authRepository
        : null,
  );

  @override
  void initState() {
    super.initState();
    _settings.load.execute().ignore();
  }

  @override
  void dispose() {
    _settings.dispose();
    _repeatedQuestions.dispose();
    _weaknessNote?.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _repeatedTab) {
      if (!_repeatedQuestions.started) {
        _repeatedQuestions.load.execute().ignore();
      } else if (index == _index) {
        // Re-selecting the tab refetches the visible view.
        _repeatedQuestions.refreshVisible().ignore();
      }
    }
    // Every visit: questions rated 1–2 in another tab must already be here.
    if (index == _weaknessTab) _weaknessNote?.refresh().ignore();
    if (index == _settingsTab) _settings.loadAccount.execute().ignore();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          ViewModelScope<ApplicationListViewModel>(
            create: () {
              final viewModel = ApplicationListViewModel(
                applicationRepository:
                    widget.dependencies.applicationRepository,
              );
              viewModel.load().ignore();
              return viewModel;
            },
            builder: (context, viewModel) => ApplicationListScreen(
              viewModel: viewModel,
              onOpenApplication: (id) => _routes.openApplication(context, id),
              onCreateApplication: () => _routes.createApplication(context),
            ),
          ),
          RepeatedQuestionsScreen(
            viewModel: _repeatedQuestions,
            onOpenCategory: (item) => _routes.openRepeatedCategory(
              context,
              categoryId: item.categoryId,
              categoryName: item.categoryName,
              questionType: item.questionType,
              summary: CategorySummary(
                companyCount: item.companyCount,
                questionCount: item.questionCount,
                averageRating: item.averageRating,
              ),
            ),
            onOpenGroup: (group) => _routes.openSimilarGroup(context, group),
            onGoToApplications: () => _selectTab(0),
          ),
          if (_weaknessNote case final viewModel?)
            WeaknessNoteScreen(
              viewModel: viewModel,
              onOpenQuestion: (note) => _routes.openWeaknessNote(context, note),
              onGoToApplications: () => _selectTab(0),
            )
          else
            ComingSoonScreen(
              title: l10n.navWeaknessNote,
              icon: Icons.flag_outlined,
            ),
          SettingsScreen(
            viewModel: _settings,
            onOpenLicenses: (appVersion) =>
                _routes.openLicenses(context, appVersion: appVersion),
            onDeleteAccount: () => _routes.openDeleteAccount(context),
            privacyPolicyUrl: widget.privacyPolicyUrl,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.work_outline),
            selectedIcon: const Icon(Icons.work),
            label: l10n.navApplications,
          ),
          NavigationDestination(
            icon: const Icon(Icons.repeat),
            label: l10n.navRepeatedQuestions,
          ),
          NavigationDestination(
            icon: const Icon(Icons.flag_outlined),
            selectedIcon: const Icon(Icons.flag),
            label: l10n.navWeaknessNote,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
