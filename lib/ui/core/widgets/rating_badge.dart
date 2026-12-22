import 'package:material_ui/material_ui.dart';

import '../../../domain/models/repeated_question.dart';
import '../../../l10n/app_localizations.dart';
import '../localization/enum_labels.dart';
import '../theme/app_status_colors.dart';
import '../theme/dimens.dart';

/// Self-rating badge "{n} · {label}" on the rating color pair: ratingLow
/// (1–2), ratingMid (3), ratingHigh (4–5). Never color only: the number and
/// the label are text.
class RatingBadge extends StatelessWidget {
  /// A single rating (1–5).
  const RatingBadge({super.key, required int this._rating}) : _average = null;

  /// An average: one decimal, half-up; label and color from the raw value
  /// rounded half-up (handoff 11).
  const RatingBadge.average({super.key, required AverageRating this._average})
    : _rating = null;

  final int? _rating;
  final AverageRating? _average;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = AppStatusColors.of(context);
    final average = _average;
    final String value;
    final int level;
    if (average != null) {
      value = average.display;
      level = average.rounded;
    } else {
      value = '${_rating!}';
      level = _rating;
    }
    final pair = switch (level) {
      <= 2 => colors.ratingLow,
      3 => colors.ratingMid,
      _ => colors.ratingHigh,
    };
    final label = ratingLabel(l10n, level);
    return Semantics(
      label: l10n.ratingSemantics(value, label),
      excludeSemantics: true,
      child: _Badge(
        color: pair.container,
        child: Text(
          l10n.ratingBadge(value, label),
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: pair.onContainer),
        ),
      ),
    );
  }
}

/// "{n}개 회사": the repeat icon on tertiaryContainer for 2+ companies
/// (tertiary is reserved for "repeated" information), a neutral
/// `business_outlined` badge for one company.
class RepeatBadge extends StatelessWidget {
  const RepeatBadge({super.key, required this.companyCount});

  final int companyCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Tertiary means "repeated across companies"; a single company gets a
    // neutral badge (decisions.md #44). The text carries the difference too.
    final repeated = companyCount >= 2;
    final background = repeated
        ? scheme.tertiaryContainer
        : scheme.surfaceContainerHighest;
    final foreground = repeated
        ? scheme.onTertiaryContainer
        : scheme.onSurfaceVariant;
    return _Badge(
      color: background,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(
              repeated ? Icons.repeat : Icons.business_outlined,
              size: AppIconSize.inBadge,
              color: foreground,
            ),
          ),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              AppLocalizations.of(context).companyCount(companyCount),
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.badgeHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: child,
    );
  }
}
