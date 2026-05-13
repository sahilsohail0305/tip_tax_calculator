import 'package:flutter/material.dart';

/// Responsive breakpoints and sizing utilities for all mobile screen sizes.
/// Usage: final r = ResponsiveUtils(context);
class ResponsiveUtils {
  final BuildContext context;
  late final MediaQueryData _mq;

  ResponsiveUtils(this.context) {
    _mq = MediaQuery.of(context);
  }

  // ── Screen dimensions ──────────────────────────────────────────────────────
  double get screenWidth => _mq.size.width;
  double get screenHeight => _mq.size.height;

  // ── Breakpoints ────────────────────────────────────────────────────────────
  /// Small phones (iPhone SE, Moto G): width < 360
  bool get isSmall => screenWidth < 360;

  /// Medium phones (iPhone 14, Pixel 7): 360 ≤ width < 414
  bool get isMedium => screenWidth >= 360 && screenWidth < 414;

  /// Large phones (iPhone Pro Max, Samsung S24 Ultra): width ≥ 414
  bool get isLarge => screenWidth >= 414;

  // ── Adaptive spacing ───────────────────────────────────────────────────────
  /// Horizontal screen padding
  double get screenPadding => isSmall
      ? 14.0
      : isMedium
          ? 18.0
          : 22.0;

  /// Vertical spacing between sections
  double get sectionSpacing => isSmall
      ? 14.0
      : isMedium
          ? 18.0
          : 24.0;

  /// Small gap (between icon and text, etc.)
  double get gapSmall => isSmall ? 6.0 : 8.0;

  /// Medium gap (between components)
  double get gapMedium => isSmall
      ? 10.0
      : isMedium
          ? 12.0
          : 16.0;

  /// Large gap (between cards)
  double get gapLarge => isSmall
      ? 12.0
      : isMedium
          ? 14.0
          : 20.0;

  // ── Adaptive font sizes ────────────────────────────────────────────────────
  double get fontXS => isSmall ? 9.0 : 10.0;
  double get fontSM => isSmall
      ? 11.0
      : isMedium
          ? 12.0
          : 13.0;
  double get fontBase => isSmall
      ? 12.0
      : isMedium
          ? 13.0
          : 14.0;
  double get fontMD => isSmall
      ? 13.0
      : isMedium
          ? 14.0
          : 15.0;
  double get fontLG => isSmall
      ? 15.0
      : isMedium
          ? 16.0
          : 18.0;
  double get fontXL => isSmall
      ? 18.0
      : isMedium
          ? 20.0
          : 22.0;
  double get font2XL => isSmall
      ? 22.0
      : isMedium
          ? 26.0
          : 28.0;
  double get fontDisplay => isSmall
      ? 38.0
      : isMedium
          ? 46.0
          : 52.0;

  // ── Adaptive icon sizes ────────────────────────────────────────────────────
  double get iconXS => isSmall ? 13.0 : 14.0;
  double get iconSM => isSmall ? 16.0 : 18.0;
  double get iconMD => isSmall
      ? 20.0
      : isMedium
          ? 22.0
          : 24.0;
  double get iconLG => isSmall
      ? 28.0
      : isMedium
          ? 34.0
          : 40.0;

  // ── Adaptive border radius ─────────────────────────────────────────────────
  double get radiusSM => isSmall ? 8.0 : 10.0;
  double get radiusMD => isSmall
      ? 10.0
      : isMedium
          ? 12.0
          : 14.0;
  double get radiusLG => isSmall
      ? 14.0
      : isMedium
          ? 16.0
          : 20.0;
  double get radiusXL => isSmall
      ? 16.0
      : isMedium
          ? 18.0
          : 20.0;

  // ── Adaptive component sizes ───────────────────────────────────────────────
  /// Height of primary action buttons
  double get buttonHeight => isSmall
      ? 44.0
      : isMedium
          ? 48.0
          : 52.0;

  /// Icon container (badge/chip) size
  double get iconContainerSM => isSmall
      ? 28.0
      : isMedium
          ? 32.0
          : 36.0;
  double get iconContainerMD => isSmall
      ? 36.0
      : isMedium
          ? 40.0
          : 44.0;
  double get iconContainerLG => isSmall
      ? 44.0
      : isMedium
          ? 48.0
          : 56.0;

  /// Card internal padding
  EdgeInsets get cardPadding => EdgeInsets.all(isSmall
      ? 12.0
      : isMedium
          ? 14.0
          : 16.0);

  /// Screen horizontal padding (as EdgeInsets)
  EdgeInsets get screenInsets => EdgeInsets.fromLTRB(
      screenPadding, isSmall ? 14.0 : 20.0, screenPadding, 0);

  /// Numpad area — dynamic height to avoid overflow on small screens
  double get numpadButtonSize => isSmall
      ? 52.0
      : isMedium
          ? 60.0
          : 68.0;

  // ── Safe area helpers ──────────────────────────────────────────────────────
  double get topPadding => _mq.padding.top;
  double get bottomPadding => _mq.padding.bottom;

  // ── Responsive value helper ────────────────────────────────────────────────
  /// Pick a value based on current screen size.
  T responsive<T>({required T small, required T medium, required T large}) {
    if (isSmall) return small;
    if (isMedium) return medium;
    return large;
  }
}
