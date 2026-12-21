import 'package:material_ui/material_ui.dart';

import '../../../domain/models/question.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/localization/enum_labels.dart';
import '../../core/theme/dimens.dart';
import '../../core/widgets/rating_badge.dart';
import '../../core/widgets/tappable_card.dart';

/// One question in 07's list: category line, question (2 lines), rating
/// badge and "답변 없음" (handoff 07 item 5).
class QuestionCard extends StatelessWidget {
  const QuestionCard({super.key, required this.question, required this.onTap});

  final Question question;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final secondary = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final noAnswer = question.answer == null;
    final label = StringBuffer(
      l10n.questionCardSemantics(
        question.questionType.label(l10n),
        question.categoryName,
        question.content,
        question.rating,
        ratingLabel(l10n, question.rating),
      ),
    );
    if (noAnswer) label.write(' ${l10n.noAnswerSentence}');

    return TappableCard(
      semanticsLabel: label.toString(),
      onTap: onTap,
      trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            categoryPath(l10n, question.questionType, question.categoryName),
            style: secondary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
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
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RatingBadge(rating: question.rating),
              if (noAnswer) Text(l10n.noAnswer, style: secondary),
            ],
          ),
        ],
      ),
    );
  }
}
