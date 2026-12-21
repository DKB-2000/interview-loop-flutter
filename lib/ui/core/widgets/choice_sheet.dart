import 'package:material_ui/material_ui.dart';

import '../theme/dimens.dart';

/// Shows a modal sheet with a title and radio options. Tapping an option
/// applies it and closes the sheet (filter/sort sheets in handoff 04).
///
/// Returns the index of the chosen option, or `null` when dismissed.
Future<int?> showChoiceSheet({
  required BuildContext context,
  required String title,
  required List<String> options,
  required int selectedIndex,
}) {
  return showModalBottomSheet<int>(
    context: context,
    useSafeArea: true,
    builder: (context) => _ChoiceSheet(
      title: title,
      options: options,
      selectedIndex: selectedIndex,
    ),
  );
}

class _ChoiceSheet extends StatelessWidget {
  const _ChoiceSheet({
    required this.title,
    required this.options,
    required this.selectedIndex,
  });

  final String title;
  final List<String> options;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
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
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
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
