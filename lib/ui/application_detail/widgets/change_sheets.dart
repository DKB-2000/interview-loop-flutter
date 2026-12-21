import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_exception.dart';
import '../../../domain/models/application.dart';
import '../../../domain/models/application_query.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/info_notice.dart';
import '../../core/widgets/result_badge.dart';

// Result and stage change sheets (handoff 05 frames 3 and 4).
//
// Both run the view model command themselves so the sheet can show progress
// and keep itself open on a recoverable failure. They close with the
// command's result on success, 404 and 409 (the screen reacts to those),
// and with `null` when cancelled.

/// Shows the 결과 변경 sheet.
Future<Result<void>?> showResultChangeSheet({
  required BuildContext context,
  required Application application,
  required Command1<void, ApplicationResult> command,
}) {
  return showModalBottomSheet<Result<void>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) =>
        _ResultChangeSheet(application: application, command: command),
  );
}

/// Shows the 단계 변경 sheet.
Future<Result<void>?> showStageChangeSheet({
  required BuildContext context,
  required Application application,
  required Command1<void, StageChange> command,
}) {
  return showModalBottomSheet<Result<void>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) =>
        _StageChangeSheet(application: application, command: command),
  );
}

/// Runs [command], then either closes the sheet with the result or returns the
/// inline error text to show (field error from a 400, else generic copy).
Future<String?> _submit<A>(
  BuildContext context,
  Command1<void, A> command,
  A argument,
  String field,
) async {
  await command.execute(argument);
  if (!context.mounted) return null;
  final result = command.result;
  switch (result) {
    case null:
      return null;
    case Ok():
    case Error(error: NotFoundException() || ConflictException()):
      Navigator.of(context).pop(result);
      return null;
    case Error(error: ValidationException(:final fieldErrors)):
      return fieldErrors[field] ??
          AppLocalizations.of(context).saveFailedInline;
    case Error():
      return AppLocalizations.of(context).saveFailedInline;
  }
}

class _ResultChangeSheet extends StatefulWidget {
  const _ResultChangeSheet({required this.application, required this.command});

  final Application application;
  final Command1<void, ApplicationResult> command;

  @override
  State<_ResultChangeSheet> createState() => _ResultChangeSheetState();
}

class _ResultChangeSheetState extends State<_ResultChangeSheet> {
  late ApplicationResult _selected = widget.application.result;
  String? _error;

  Future<void> _save() async {
    setState(() => _error = null);
    final error = await _submit(context, widget.command, _selected, 'result');
    if (mounted && error != null) setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final application = widget.application;
    return ListenableBuilder(
      listenable: widget.command,
      builder: (context, _) {
        final running = widget.command.running;
        return _SheetFrame(
          title: l10n.resultSheetTitle,
          error: _error,
          running: running,
          canSave: _selected != application.result,
          onSave: _save,
          children: [
            RadioGroup<ApplicationResult>(
              groupValue: _selected,
              onChanged: (value) {
                if (value != null && !running) {
                  setState(() => _selected = value);
                }
              },
              child: Column(
                children: [
                  for (final result in ApplicationResult.values)
                    RadioListTile<ApplicationResult>(
                      value: result,
                      enabled: !running,
                      minTileHeight: AppSizes.resultOptionMinHeight,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      title: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ResultBadge(result: result),
                      ),
                    ),
                ],
              ),
            ),
            if (application.result == ApplicationResult.inProgress)
              _Notice(
                icon: Icons.info_outline,
                text: l10n.resultSheetNotice(application.stageType.label(l10n)),
              ),
          ],
        );
      },
    );
  }
}

class _StageChangeSheet extends StatefulWidget {
  const _StageChangeSheet({required this.application, required this.command});

  final Application application;
  final Command1<void, StageChange> command;

  @override
  State<_StageChangeSheet> createState() => _StageChangeSheetState();
}

class _StageChangeSheetState extends State<_StageChangeSheet> {
  late StageType _selected = widget.application.stageType;
  late final _nameController = TextEditingController(
    text: widget.application.stageName ?? '',
  );
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _onNameChanged() => setState(() {});

  bool get _isChanged {
    final name = _nameController.text.trim();
    return _selected != widget.application.stageType ||
        name != (widget.application.stageName ?? '');
  }

  Future<void> _save() async {
    setState(() => _error = null);
    final error = await _submit(
      context,
      widget.command,
      StageChange(stageType: _selected, stageName: _nameController.text),
      'stageType',
    );
    if (mounted && error != null) setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.command,
      builder: (context, _) {
        final running = widget.command.running;
        return _SheetFrame(
          title: l10n.stageSheetTitle,
          error: _error,
          running: running,
          canSave: _isChanged,
          onSave: _save,
          children: [
            RadioGroup<StageType>(
              groupValue: _selected,
              onChanged: (value) {
                if (value != null && !running) {
                  setState(() => _selected = value);
                }
              },
              child: Column(
                children: [
                  for (final stage in StageType.values)
                    RadioListTile<StageType>(
                      value: stage,
                      enabled: !running,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      title: Text(stage.label(l10n)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                0,
              ),
              child: TextField(
                controller: _nameController,
                enabled: !running,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: l10n.stageNameLabel,
                  helperText: l10n.stageNameHelper,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Title, scrollable body, inline error and 취소 / 저장 actions. Moves up
/// with the keyboard.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.children,
    required this.error,
    required this.running,
    required this.canSave,
    required this.onSave,
  });

  final String title;
  final List<Widget> children;
  final String? error;
  final bool running;
  final bool canSave;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.xl,
              AppSpacing.sm,
            ),
            child: Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.titleLarge),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
          if (error case final error?)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                0,
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            child: OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: AppSpacing.sm,
              overflowAlignment: OverflowBarAlignment.end,
              children: [
                TextButton(
                  onPressed: running ? null : () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: canSave && !running ? onSave : null,
                  child: running
                      ? Semantics(
                          label: l10n.saving,
                          child: const SizedBox.square(
                            dimension: AppIconSize.inButton,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : Text(l10n.save),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Info / lock notice: icon + body text on surfaceContainerHighest.
class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: InfoNotice(icon: icon, text: text),
    );
  }
}
