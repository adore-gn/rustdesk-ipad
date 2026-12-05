import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../common.dart';
import '../models/model.dart';

/// macOS-inspired Space Gray glassmorphism design tokens for iPadOS.
class IpadMacColors {
  static const Color bgMain = Color(0xFF1C1C1E);
  static const Color bgCanvas = Color(0xFF18191D);
  static const Color sidebarGlass = Color(0xD925262B); // ~85% opacity
  static const Color cardBg = Color(0xFF282A2E);
  static const Color cardBgHover = Color(0xFF2F3238);
  static const Color inputBg = Color(0xFF23252A);
  static const Color idCardBg = Color(0x991C1D22);
  static const Color toolbarGlass = Color(0xD61E1F24); // ~84% opacity
  static const Color toolbarCollapsedGlass = Color(0xB81E1F24);

  static const Color borderHairline = Color(0x14FFFFFF); // rgba(255,255,255,0.08)
  static const Color borderMedium = Color(0x1FFFFFFF); // rgba(255,255,255,0.12)
  static const Color sidebarActivePill = Color(0x1CFFFFFF);

  static const Color accentBlue = Color(0xFF0A84FF);
  static const Color accentBlueGlow = Color(0x550A84FF);
  static const Color onlineGreen = Color(0xFF30D158);
  static const Color offlineGray = Color(0xFF6E717A);
  static const Color dangerRed = Color(0xFFFF453A);

  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFFAEAEB2);
  static const Color textMuted = Color(0xFF7D7E85);
}

/// Returns true when running on iOS/iPadOS with a tablet-class screen.
bool isIpadLayout(BuildContext context) {
  if (!isIOS) return false;
  final size = MediaQuery.of(context).size;
  return size.shortestSide >= 600 || size.width >= 720;
}

/// Returns true when the Space Gray macOS glass card style should be used.
bool isMacGlassCardLayout(BuildContext context) {
  return isIpadLayout(context) || isWindows;
}

/// Picks the best supported remote resolution matching the iPad aspect ratio.
///
/// Filters resolutions so neither dimension exceeds the original remote screen
/// bounds ([maxWidth] x [maxHeight]), then picks the candidate whose aspect
/// ratio is closest to [targetRatio] (with ties within 0.015 broken by larger
/// pixel area for maximum sharpness).
Resolution? pickBestIpadResolution({
  required List<Resolution> resolutions,
  required double targetRatio,
  required int maxWidth,
  required int maxHeight,
}) {
  if (resolutions.isEmpty || targetRatio <= 0) return null;

  final bounded = resolutions
      .where((r) =>
          r.width > 0 &&
          r.height > 0 &&
          (maxWidth <= 0 || r.width <= maxWidth) &&
          (maxHeight <= 0 || r.height <= maxHeight))
      .toList();
  final candidates = bounded.isNotEmpty ? bounded : resolutions;

  Resolution? best;
  double bestDiff = double.infinity;
  int bestArea = -1;

  for (final r in candidates) {
    if (r.width <= 0 || r.height <= 0) continue;
    final ratio = r.width / r.height;
    final diff = (ratio - targetRatio).abs();
    final area = r.width * r.height;

    final significantlyCloser = diff < bestDiff - 0.015;
    final withinTieWindow = (diff - bestDiff).abs() <= 0.015;
    if (best == null ||
        significantlyCloser ||
        (withinTieWindow && area > bestArea)) {
      best = r;
      bestDiff = diff;
      bestArea = area;
    }
  }
  return best;
}

/// Computes the landscape aspect ratio of the current device screen.
double currentIpadLandscapeRatio(BuildContext context) {
  final size = MediaQuery.of(context).size;
  final longSide = math.max(size.width, size.height);
  final shortSide = math.min(size.width, size.height);
  if (shortSide <= 0) return 2360.0 / 1640.0;
  return longSide / shortSide;
}

/// Reusable frosted glass surface widget.
class FrostedGlassContainer extends StatelessWidget {
  final Widget child;
  final Color color;
  final double blurSigma;
  final BorderRadius? borderRadius;
  final Border? border;
  final EdgeInsetsGeometry? padding;
  final List<BoxShadow>? boxShadow;

  const FrostedGlassContainer({
    Key? key,
    required this.child,
    this.color = IpadMacColors.sidebarGlass,
    this.blurSigma = 22,
    this.borderRadius,
    this.border,
    this.padding,
    this.boxShadow,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.zero;
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: color,
            borderRadius: radius,
            border: border,
            boxShadow: boxShadow,
          ),
          child: child,
        ),
      ),
    );
  }
}
