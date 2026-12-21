import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// Review text collapsed to [collapsedLines] with "더 보기" / "접기". The
/// button only appears when the text actually overflows (handoff 07 item 3).
class ExpandableReview extends StatefulWidget {
  const ExpandableReview({
    super.key,
    required this.text,
    this.collapsedLines = 6,
  });

  final String text;
  final int collapsedLines;

  @override
  State<ExpandableReview> createState() => _ExpandableReviewState();
}

class _ExpandableReviewState extends State<ExpandableReview> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyLarge;
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: widget.collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.localeOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              style: style,
              maxLines: _expanded ? null : widget.collapsedLines,
              overflow: _expanded ? null : TextOverflow.ellipsis,
            ),
            if (overflows)
              Semantics(
                label: _expanded
                    ? l10n.showLessReviewSemantics
                    : l10n.showMoreReviewSemantics,
                excludeSemantics: true,
                button: true,
                onTap: _toggle,
                child: TextButton(
                  onPressed: _toggle,
                  child: Text(_expanded ? l10n.showLess : l10n.showMore),
                ),
              ),
          ],
        );
      },
    );
  }

  void _toggle() => setState(() => _expanded = !_expanded);
}
