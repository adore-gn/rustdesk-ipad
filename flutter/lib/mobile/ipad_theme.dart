import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../common.dart';
import '../models/model.dart';

/// Legacy dark-only constants kept for backward compatibility.
class IpadMacColors {
  static const Color bgMain = Color(0xFF1C1C1E);
  static const Color bgCanvas = Color(0xFF18191D);
  static const Color sidebarGlass = Color(0xD925262B);
  static const Color cardBg = Color(0xFF282A2E);
  static const Color cardBgHover = Color(0xFF2F3238);
  static const Color inputBg = Color(0xFF23252A);
  static const Color idCardBg = Color(0x991C1D22);
  static const Color toolbarGlass = Color(0xD61E1F24);
  static const Color toolbarCollapsedGlass = Color(0xB81E1F24);

  static const Color borderHairline = Color(0x14FFFFFF);
  static const Color borderMedium = Color(0x1FFFFFFF);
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

/// Dynamic Dark (Space Gray) & Light (Frost White) design tokens for Vela.
class VelaPalette {
  final bool isDark;
  final Color bgMain;
  final Color sidebarGlass;
  final Color cardBg;
  final Color inputBg;
  final Color idCardBg;
  final Color toolbarGlass;
  final Color orbGlass;
  final Color borderHairline;
  final Color borderMedium;
  final Color sidebarActivePill;
  final Color accentBlue;
  final Color accentBlueGlow;
  final Color onlineGreen;
  final Color offlineGray;
  final Color dangerRed;
  final Color warningOrange;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color subtleChipBg;

  const VelaPalette({
    required this.isDark,
    required this.bgMain,
    required this.sidebarGlass,
    required this.cardBg,
    required this.inputBg,
    required this.idCardBg,
    required this.toolbarGlass,
    required this.orbGlass,
    required this.borderHairline,
    required this.borderMedium,
    required this.sidebarActivePill,
    required this.accentBlue,
    required this.accentBlueGlow,
    required this.onlineGreen,
    required this.offlineGray,
    required this.dangerRed,
    required this.warningOrange,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.subtleChipBg,
  });

  static const VelaPalette dark = VelaPalette(
    isDark: true,
    bgMain: Color(0xFF1C1C1E),
    sidebarGlass: Color(0xDB25262B),
    cardBg: Color(0xFF282A2E),
    inputBg: Color(0xFF23252A),
    idCardBg: Color(0xB31A1B20),
    toolbarGlass: Color(0xD91E1F24),
    orbGlass: Color(0xCC22242B),
    borderHairline: Color(0x14FFFFFF),
    borderMedium: Color(0x22FFFFFF),
    sidebarActivePill: Color(0x1CFFFFFF),
    accentBlue: Color(0xFF0A84FF),
    accentBlueGlow: Color(0x550A84FF),
    onlineGreen: Color(0xFF30D158),
    offlineGray: Color(0xFF6E717A),
    dangerRed: Color(0xFFFF453A),
    warningOrange: Color(0xFFFF9F0A),
    textPrimary: Color(0xFFF5F5F7),
    textSecondary: Color(0xFFAEAEB2),
    textMuted: Color(0xFF7D7E85),
    subtleChipBg: Color(0x14FFFFFF),
  );

  static const VelaPalette light = VelaPalette(
    isDark: false,
    bgMain: Color(0xFFF6F7FB),
    sidebarGlass: Color(0xE0EFF1F6),
    cardBg: Color(0xFFFFFFFF),
    inputBg: Color(0xFFFFFFFF),
    idCardBg: Color(0xD9FFFFFF),
    toolbarGlass: Color(0xE0FFFFFF),
    orbGlass: Color(0xD9FFFFFF),
    borderHairline: Color(0x140F172A),
    borderMedium: Color(0x220F172A),
    sidebarActivePill: Color(0x1A007AFF),
    accentBlue: Color(0xFF007AFF),
    accentBlueGlow: Color(0x38007AFF),
    onlineGreen: Color(0xFF28CD41),
    offlineGray: Color(0xFF9CA3AF),
    dangerRed: Color(0xFFFF3B30),
    warningOrange: Color(0xFFFF9500),
    textPrimary: Color(0xFF1C1C1E),
    textSecondary: Color(0xFF5C606A),
    textMuted: Color(0xFF8E929D),
    subtleChipBg: Color(0x0D0F172A),
  );

  static VelaPalette of(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? dark : light;
  }
}

/// Pure-vector Vela sail brand logo mark (zero external asset dependency).
class VelaLogoMark extends StatelessWidget {
  final double size;
  final bool withBadge;

  const VelaLogoMark({
    Key? key,
    this.size = 38,
    this.withBadge = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sail = CustomPaint(
      size: Size.square(withBadge ? size * 0.56 : size),
      painter: _VelaSailPainter(color: Colors.white),
    );
    if (!withBadge) {
      return CustomPaint(
        size: Size.square(size),
        painter: _VelaSailPainter(color: VelaPalette.of(context).textPrimary),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.27),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF38BDF8), Color(0xFF0A84FF)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x440A84FF),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: sail,
    );
  }
}

class _VelaSailPainter extends CustomPainter {
  final Color color;
  _VelaSailPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sailPaint = Paint()
      ..color = color.withOpacity(0.96)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(w * 0.16, h * 0.78)
      ..quadraticBezierTo(w * 0.48, h * 0.50, w * 0.58, h * 0.12)
      ..quadraticBezierTo(w * 0.78, h * 0.42, w * 0.84, h * 0.78)
      ..close();
    canvas.drawPath(path, sailPaint);

    final basePaint = Paint()
      ..color = color
      ..strokeWidth = h * 0.09
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(w * 0.15, h * 0.90),
      Offset(w * 0.85, h * 0.90),
      basePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _VelaSailPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Returns true when running on iOS/iPadOS with a tablet-class screen.
bool isIpadLayout(BuildContext context) {
  if (!isIOS) return false;
  final size = MediaQuery.of(context).size;
  return size.shortestSide >= 600 || size.width >= 720;
}

/// Returns true when the Vela macOS glass card style should be used.
bool isMacGlassCardLayout(BuildContext context) {
  return isIpadLayout(context) || isWindows;
}

/// Picks the best supported remote resolution matching the iPad aspect ratio.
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
