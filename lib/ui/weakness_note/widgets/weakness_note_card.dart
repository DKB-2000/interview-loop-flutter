import 'package:material_ui/material_ui.dart';

import '../../../domain/models/weakness_note.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/localization/formatters.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/rating_badge.dart';
import '../../core/widgets/tappable_card.dart';

/// One 약점 노트 item (handoff 13 item 5). The body opens the question; the
/// button below it is a separate target that toggles 준비 완료.
class WeaknessNoteCard extends StatelessWidget {
  const WeaknessNoteCard({
    super.key,
    required this.note,
    required this.today,
    required this.onTap,
    required this.onToggle,
  });

  final WeaknessNote note;
  final DateTime today;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final question = note.question;
    final semantics = [
      question.content,
      l10n.weaknessSemanticsRating(
        question.rating,
        ratingLabel(l10n, question.rating),
      ),
      if (note.isRepeated) l10n.companyCount(note.companyCount),
      l10n.weaknessSemanticsRecent(
        question.companyName,
        question.round,
        formatRecentDateForSemantics(question.interviewedAt, today),
      ),
      l10n.weaknessSemanticsOpen,
    ].join('. ');
    return TappableCard(
      semanticsLabel: semantics,
      onTap: onTap,
      footer: Padding(
        // The button's 48 dp target adds 4 dp above and below it.
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: _PreparedButton(prepared: note.prepared, onPressed: onToggle),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question.content,
            style: theme.textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              RatingBadge(rating: question.rating),
              if (note.isRepeated) RepeatBadge(companyCount: note.companyCount),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.weaknessRecent(
              question.companyName,
              question.round,
              formatRecentDate(question.interviewedAt, today),
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _PreparedButton extends StatelessWidget {
  const _PreparedButton({required this.prepared, required this.onPressed});

  final bool prepared;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const icon = Icon(Icons.check, size: AppIconSize.inButton);
    if (!prepared) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon,
        label: Text(l10n.markPrepared),
      );
    }
    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: l10n.preparedSemantics,
      onTapHint: l10n.unprepareTapHint,
      onTap: onPressed,
      child: FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: icon,
        label: Text(l10n.prepared),
      ),
    );
  }
}
