import 'dart:math' as math;

import 'package:flutter/material.dart';

/// MediaQuery-based responsive helpers for layout, spacing, and grid.
/// Use these throughout the app for consistent responsiveness.

// Breakpoints (Material guidelines)
const double _breakpointCompact = 600;
const double _breakpointMedium = 900;

/// Returns [MediaQueryData] for the current [context].
MediaQueryData mediaQuery(BuildContext context) => MediaQuery.of(context);

/// IME / keyboard overlap inset (pixels).
double keyboardInset(BuildContext context) =>
    MediaQuery.viewInsetsOf(context).bottom;

/// Max content width for centered auth-style forms (phones use full width).
double authFormMaxWidth(BuildContext context) {
  final w = screenWidth(context);
  final pad = horizontalPaddingValue(context);
  final avail = w - 2 * pad;
  if (isExpanded(context)) return math.min(avail, 540);
  if (isMedium(context)) return math.min(avail, 480);
  return avail;
}

/// Primary title on sign-in / register-style screens.
double authScreenTitleFontSize(BuildContext context) {
  if (isExpanded(context)) return 28;
  if (isMedium(context)) return 26;
  return 24;
}

/// Logo width on auth headers (slightly larger on tablets).
double authHeaderLogoWidth(BuildContext context) {
  if (isExpanded(context)) return 88;
  if (isMedium(context)) return 80;
  return 72;
}

/// Scrollable body: horizontal padding from breakpoints, extra bottom padding
/// when the keyboard is open, drag-to-dismiss keyboard, centered max width on tablets.
class KeyboardFriendlyScrollBody extends StatelessWidget {
  const KeyboardFriendlyScrollBody({
    super.key,
    required this.child,
    this.additionalTopPadding = 0,
  });

  final Widget child;
  final double additionalTopPadding;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final h = horizontalPaddingValue(context);
    final bottom = mq.viewInsets.bottom + sectionSpacing(context) + 24;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const ClampingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(h, additionalTopPadding, h, bottom),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: authFormMaxWidth(context)),
          child: child,
        ),
      ),
    );
  }
}

/// Screen size.
Size screenSize(BuildContext context) => mediaQuery(context).size;
double screenWidth(BuildContext context) => screenSize(context).width;
double screenHeight(BuildContext context) => screenSize(context).height;

/// Safe area insets (status bar, notch, etc.).
EdgeInsets padding(BuildContext context) => mediaQuery(context).padding;

/// Device type from width.
bool isCompact(BuildContext context) =>
    screenWidth(context) < _breakpointCompact;
bool isMediumOrLarger(BuildContext context) =>
    screenWidth(context) >= _breakpointCompact;
bool isMedium(BuildContext context) =>
    screenWidth(context) >= _breakpointCompact &&
    screenWidth(context) < _breakpointMedium;
bool isExpanded(BuildContext context) =>
    screenWidth(context) >= _breakpointMedium;

/// Horizontal padding (percentage of width, clamped).
double horizontalPaddingValue(BuildContext context) {
  final w = screenWidth(context);
  if (w >= _breakpointMedium) return (w * 0.06).clamp(24, 48);
  if (w >= _breakpointCompact) return (w * 0.04).clamp(18, 28);
  return (w * 0.045).clamp(14, 20);
}

/// [EdgeInsets] for horizontal screen padding.
EdgeInsets horizontalPadding(BuildContext context) =>
    EdgeInsets.symmetric(horizontal: horizontalPaddingValue(context));

/// Vertical section spacing.
double sectionSpacing(BuildContext context) {
  if (isExpanded(context)) return 24;
  if (isMedium(context)) return 20;
  return 16;
}

/// Small vertical spacing (e.g. between title and list).
double smallSpacing(BuildContext context) {
  if (isExpanded(context)) return 16;
  return 12;
}

/// Grid: number of columns.
int gridCrossAxisCount(BuildContext context) {
  if (isExpanded(context)) return 4;
  if (isMedium(context)) return 3;
  return 2;
}

/// Grid: main axis spacing.
double gridMainAxisSpacing(BuildContext context) {
  if (isExpanded(context)) return 20;
  if (isMedium(context)) return 16;
  return 8;
}

/// Grid: cross axis spacing.
double gridCrossAxisSpacing(BuildContext context) {
  if (isExpanded(context)) return 20;
  if (isMedium(context)) return 16;
  return 12;
}

/// Grid: child aspect ratio (width / height).
double gridChildAspectRatio(BuildContext context) {
  if (isExpanded(context)) return 0.78;
  if (isMedium(context)) return 0.8;
  return 0.8;
}

/// Grid: child aspect ratio when each cell has an extra action button (e.g. wishlist "Move to cart").
double gridChildAspectRatioWithAction(BuildContext context) {
  if (isExpanded(context)) return 0.62;
  if (isMedium(context)) return 0.65;
  return 0.65;
}

/// Carousel banner max height (from top, excluding safe area).
double carouselMaxHeight(BuildContext context) {
  final w = screenWidth(context);
  final h = screenHeight(context);
  if (isExpanded(context)) return (h * 0.32).clamp(280, 400);
  if (isMedium(context)) return (w * 0.5).clamp(220, 320);
  return (w * 0.52).clamp(200, 280);
}

/// Height for onboarding carousel (balanced so images are visible but don't overflow).
double onboardingCarouselHeight(BuildContext context) {
  final h = screenHeight(context);
  if (isExpanded(context)) return (h * 0.36).clamp(280, 380);
  if (isMedium(context)) return (h * 0.38).clamp(260, 340);
  return (h * 0.40).clamp(240, 320);
}

/// Category horizontal list height.
double categoryListHeight(BuildContext context) {
  if (isExpanded(context)) return 150;
  if (isMedium(context)) return 140;
  return 130;
}

/// Section title font size.
double sectionTitleFontSize(BuildContext context) {
  if (isExpanded(context)) return 20;
  if (isMedium(context)) return 19;
  return 18;
}

/// Carousel dot size (active / inactive).
double carouselDotSizeActive(BuildContext context) =>
    isCompact(context) ? 10 : 12;
double carouselDotSizeInactive(BuildContext context) =>
    isCompact(context) ? 8 : 10;

/// Search bar + profile row: avatar radius.
double headerAvatarRadius(BuildContext context) {
  if (isExpanded(context)) return 22;
  if (isMedium(context)) return 28;
  return 24;
}

/// Category item: avatar radius in horizontal list.
double categoryAvatarRadius(BuildContext context) {
  if (isExpanded(context)) return 32;
  if (isMedium(context)) return 30;
  return 30;
}

/// Category item: max width for label.
double categoryLabelMaxWidth(BuildContext context) {
  if (isExpanded(context)) return 140;
  return 120;
}

/// Empty state image height (e.g. empty cart, empty wishlist).
double emptyStateImageHeight(BuildContext context) {
  if (isExpanded(context)) return 180;
  if (isMedium(context)) return 160;
  return 150;
}

/// Default content padding (all sides).
double defaultPadding(BuildContext context) {
  if (isExpanded(context)) return 24;
  if (isMedium(context)) return 20;
  return 16;
}

/// Body text / subtitle font size.
double bodyFontSize(BuildContext context) {
  if (isExpanded(context)) return 16;
  return 15;
}

/// Title font size for empty states.
double emptyStateTitleFontSize(BuildContext context) {
  if (isExpanded(context)) return 22;
  return 20;
}
