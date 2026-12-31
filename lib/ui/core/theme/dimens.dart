// Spacing and shape tokens from design/tokens.md (sections 3 and 4).
// Widgets use these instead of magic numbers.

/// Spacing scale (dp, 4 dp grid).
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Screen horizontal margin on compact windows.
  static const double screenMargin = lg;

  /// Bottom padding for scroll content under an Extended FAB (56+16+16).
  static const double fabClearance = 88;

  /// Max content width on windows ≥ 600 dp.
  static const double maxContentWidth = 640;
}

/// Corner radii per M3 shape size.
abstract final class AppRadius {
  static const double extraSmall = 4;
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double extraLarge = 28;
}

/// Icon sizes.
abstract final class AppIconSize {
  static const double standard = 24;
  static const double inButton = 18;
  static const double inBadge = 16;

  /// Leading icon of a row notice (handoff 10 item 6).
  static const double notice = 20;
  static const double illustration = 48;
}

/// Component sizes that are not spacing tokens (tokens.md §3 notes).
abstract final class AppSizes {
  static const double badgeHeight = 24;
  static const double pagerFooterHeight = 72;
  static const double illustrationCircle = 80;
  static const double minTouchTarget = 48;
  static const double infoKeyColumn = 64;
  static const double statusLabelColumn = 36;
  static const double statusRowMinHeight = 64;
  static const double resultOptionMinHeight = 56;
  static const double skeletonLineHeight = 14;
  static const double linkCardMinHeight = 64;
  static const double chipSkeletonHeight = 32;
  static const double segmentSkeletonHeight = 40;

  /// Progress bar in 13's summary card (handoff 13 item 3).
  static const double progressBarHeight = 4;

  /// Row of the "내 카테고리 관리" sheet (handoff 10 item 6).
  static const double manageRowMinHeight = 56;

  /// Width of 08's round number field (handoff 08 item 3.1).
  static const double roundFieldWidth = 120;

  /// Key column of the licenses page's model cards (handoff 14 frame 9).
  static const double licenseKeyColumn = 72;

  /// Account row of 14 and its skeleton bars (handoff 14).
  static const double accountRowMinHeight = 72;
  static const double accountSkeletonWidth = 200;
  static const double accountSubtitleSkeletonWidth = 96;
}
