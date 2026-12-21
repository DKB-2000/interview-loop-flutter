import 'package:material_ui/material_ui.dart';

/// A container color and the content color drawn on it.
@immutable
class StatusColorPair {
  const StatusColorPair({required this.container, required this.onContainer});

  final Color container;
  final Color onContainer;

  static StatusColorPair lerp(StatusColorPair a, StatusColorPair b, double t) {
    return StatusColorPair(
      container: Color.lerp(a.container, b.container, t)!,
      onContainer: Color.lerp(a.onContainer, b.onContainer, t)!,
    );
  }
}

/// Extended colors from design/tokens.md ("AppStatusColors"). Status is
/// always shown with icon + text, never by color alone.
@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.resultInProgress,
    required this.resultPassed,
    required this.resultRejected,
    required this.resultWithdrawn,
  });

  static const light = AppStatusColors(
    resultInProgress: StatusColorPair(
      container: Color(0xFFD6E3FF),
      onContainer: Color(0xFF284777),
    ),
    resultPassed: StatusColorPair(
      container: Color(0xFFCDEDA3),
      onContainer: Color(0xFF354E16),
    ),
    resultRejected: StatusColorPair(
      container: Color(0xFFFFDAD6),
      onContainer: Color(0xFF93000A),
    ),
    resultWithdrawn: StatusColorPair(
      container: Color(0xFFE2E2E9),
      onContainer: Color(0xFF44474E),
    ),
  );

  static const dark = AppStatusColors(
    resultInProgress: StatusColorPair(
      container: Color(0xFF284777),
      onContainer: Color(0xFFD6E3FF),
    ),
    resultPassed: StatusColorPair(
      container: Color(0xFF354E16),
      onContainer: Color(0xFFCDEDA3),
    ),
    resultRejected: StatusColorPair(
      container: Color(0xFF93000A),
      onContainer: Color(0xFFFFDAD6),
    ),
    resultWithdrawn: StatusColorPair(
      container: Color(0xFF33353A),
      onContainer: Color(0xFFC4C6D0),
    ),
  );

  final StatusColorPair resultInProgress;
  final StatusColorPair resultPassed;
  final StatusColorPair resultRejected;
  final StatusColorPair resultWithdrawn;

  /// Self-rating 1–2 (reuses the rejected pair, tokens.md).
  StatusColorPair get ratingLow => resultRejected;

  /// Self-rating 3 (reuses the withdrawn pair).
  StatusColorPair get ratingMid => resultWithdrawn;

  /// Self-rating 4–5 (reuses the passed pair).
  StatusColorPair get ratingHigh => resultPassed;

  /// Reads the extension from [context]'s theme.
  static AppStatusColors of(BuildContext context) =>
      Theme.of(context).extension<AppStatusColors>()!;

  @override
  AppStatusColors copyWith({
    StatusColorPair? resultInProgress,
    StatusColorPair? resultPassed,
    StatusColorPair? resultRejected,
    StatusColorPair? resultWithdrawn,
  }) {
    return AppStatusColors(
      resultInProgress: resultInProgress ?? this.resultInProgress,
      resultPassed: resultPassed ?? this.resultPassed,
      resultRejected: resultRejected ?? this.resultRejected,
      resultWithdrawn: resultWithdrawn ?? this.resultWithdrawn,
    );
  }

  @override
  AppStatusColors lerp(AppStatusColors? other, double t) {
    if (other == null) return this;
    return AppStatusColors(
      resultInProgress: StatusColorPair.lerp(
        resultInProgress,
        other.resultInProgress,
        t,
      ),
      resultPassed: StatusColorPair.lerp(resultPassed, other.resultPassed, t),
      resultRejected: StatusColorPair.lerp(
        resultRejected,
        other.resultRejected,
        t,
      ),
      resultWithdrawn: StatusColorPair.lerp(
        resultWithdrawn,
        other.resultWithdrawn,
        t,
      ),
    );
  }
}
