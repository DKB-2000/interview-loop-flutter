import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../theme/dimens.dart';

/// Shows a modal sheet with a title and radio options. Tapping an option
/// applies it and closes the sheet (filter/sort sheets in handoff 04).
///
/// Returns the index of the chosen option, or `null` when dismissed.
///
/// With [showCloseButton] (06's stage sheet) the header gets a visible
/// "닫기", the sheet has a drag handle and scrolls when taller than 90 % of
/// the screen (large text).
Future<int?> showChoiceSheet({
  required BuildContext context,
  required String title,
  required List<String> options,
  required int selectedIndex,
  bool showCloseButton = false,
}) {
  return showModalBottomSheet<int>(
    context: context,
    useSafeArea: true,
    showDragHandle: showCloseButton ? true : null,
    isScrollControlled: showCloseButton,
    backgroundColor: showCloseButton
        ? Theme.of(context).colorScheme.surfaceContainerLow
        : null,
    constraints: showCloseButton
        ? BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9)
        : null,
    builder: (context) => _ChoiceSheet(
      title: title,
      options: options,
      selectedIndex: selectedIndex,
      showCloseButton: showCloseButton,
    ),
  );
}

class _ChoiceSheet extends StatelessWidget {
  const _ChoiceSheet({
    required this.title,
    required this.options,
    required this.selectedIndex,
    required this.showCloseButton,
  });

  final String title;
  final List<String> options;
  final int selectedIndex;
  final bool showCloseButton;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.xl,
            0,
            showCloseButton ? AppSpacing.sm : AppSpacing.xl,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              if (showCloseButton)
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(AppLocalizations.of(context).close),
                ),
            ],
          ),
        ),
        Flexible(
          child: RadioGroup<int>(
            groupValue: selectedIndex,
            onChanged: (index) => Navigator.of(context).pop(index),
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              itemCount: options.length,
              itemBuilder: (context, index) => RadioListTile<int>(
                value: index,
                title: Text(options[index]),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
