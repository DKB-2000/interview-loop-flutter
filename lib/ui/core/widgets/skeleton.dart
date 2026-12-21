import 'package:material_ui/material_ui.dart';

import '../theme/dimens.dart';

/// A static placeholder bar for loading skeletons.
class SkeletonBar extends StatelessWidget {
  const SkeletonBar({
    super.key,
    required this.widthFactor,
    this.height = AppSizes.skeletonLineHeight,
  });

  /// Fraction of the available width.
  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppRadius.extraSmall),
        ),
      ),
    );
  }
}
