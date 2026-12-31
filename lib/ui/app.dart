import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../config/dependencies.dart';
import '../domain/models/auth.dart';
import '../l10n/app_localizations.dart';
import 'auth/view_models/login_view_model.dart';
import 'auth/widgets/login_screen.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/view_model_scope.dart';
import 'shell/app_routes.dart';
import 'shell/app_shell.dart';

/// Root widget: theme from design/tokens.md, Korean localization, and the
/// session guard.
///
/// With [requireLogin], the session state alone decides between 02 로그인 and
/// the app; no screen navigates there itself. Each change builds a new
/// [MaterialApp], so every route, dialog, SnackBar, tab and view model of the
/// old session is gone: one account never sees another's data.
class InterviewLoopApp extends StatefulWidget {
  const InterviewLoopApp({
    super.key,
    required this.dependencies,
    this.requireLogin = false,
    this.weaknessNote = false,
    this.privacyPolicyUrl,
  });

  final AppDependencies dependencies;
  final bool requireLogin;

  /// Whether tab 3 is 13 약점 노트 (else a placeholder).
  final bool weaknessNote;
  final Uri? privacyPolicyUrl;

  @override
  State<InterviewLoopApp> createState() => _InterviewLoopAppState();
}

class _InterviewLoopAppState extends State<InterviewLoopApp> {
  late final _auth = widget.dependencies.authRepository;
  late AuthState _state = _auth.state.value;
  int _session = 0;

  @override
  void initState() {
    super.initState();
    if (!widget.requireLogin) return;
    _auth.state.addListener(_onSessionChanged);
    // Normally done before the first frame (main).
    if (_state.status == AuthStatus.unknown) _auth.restore().ignore();
  }

  @override
  void dispose() {
    _auth.state.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    final next = _auth.state.value;
    if (_state.status == AuthStatus.signedOut &&
        next.status == AuthStatus.signedIn) {
      // Offers to save the password; must run before the form is disposed.
      TextInput.finishAutofillContext();
    }
    setState(() {
      _state = next;
      _session++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      key: ValueKey(_session),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: widget.requireLogin ? _guardedHome() : _shell(),
    );
  }

  Widget _guardedHome() => switch (_state.status) {
    AuthStatus.unknown => const Scaffold(),
    AuthStatus.signedIn => _ArrivalMessage(
      message: _state.newAccount ? (l10n) => l10n.signUpDone : null,
      child: _shell(),
    ),
    AuthStatus.signedOut => _ArrivalMessage(
      message: _state.reason == SignOutReason.accountDeleted
          ? (l10n) => l10n.accountDeletedMessage
          : null,
      child: _login(),
    ),
  };

  Widget _shell() => AppShell(
    dependencies: widget.dependencies,
    showAccount: widget.requireLogin,
    showWeaknessNote: widget.weaknessNote,
    privacyPolicyUrl: widget.privacyPolicyUrl,
  );

  Widget _login() => ViewModelScope<LoginViewModel>(
    create: () => LoginViewModel(authRepository: _auth),
    builder: (context, viewModel) => LoginScreen(
      viewModel: viewModel,
      onOpenSignUp: () =>
          AppRoutes(dependencies: widget.dependencies)
              .openSignUp(context, privacyPolicyUrl: widget.privacyPolicyUrl),
    ),
  );
}

/// Shows [message] once, as a SnackBar over [child].
class _ArrivalMessage extends StatefulWidget {
  const _ArrivalMessage({required this.message, required this.child});

  final String Function(AppLocalizations l10n)? message;
  final Widget child;

  @override
  State<_ArrivalMessage> createState() => _ArrivalMessageState();
}

class _ArrivalMessageState extends State<_ArrivalMessage> {
  @override
  void initState() {
    super.initState();
    final message = widget.message;
    if (message == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message(AppLocalizations.of(context)))),
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
