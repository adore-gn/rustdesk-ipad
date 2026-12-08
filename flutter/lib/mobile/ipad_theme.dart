import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../common.dart';
import '../models/model.dart';
import '../models/platform_model.dart';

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
  final Color? sailColor;

  const VelaLogoMark({
    Key? key,
    this.size = 38,
    this.withBadge = true,
    this.sailColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sail = CustomPaint(
      size: Size.square(withBadge ? size * 0.56 : size),
      painter: _VelaSailPainter(color: sailColor ?? Colors.white),
    );
    if (!withBadge) {
      return CustomPaint(
        size: Size.square(size),
        painter: _VelaSailPainter(
            color: sailColor ?? VelaPalette.of(context).textPrimary),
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

/// Persistent custom color & glass opacity for the iPad floating orb.
class VelaOrbStyle {
  static const String _kColorKey = 'vela_orb_color';
  static const String _kOpacityKey = 'vela_orb_opacity';
  static const Color defaultColor = Color(0xFF38BDF8); // Light Sky Glass Blue
  static const double defaultOpacity = 0.78;

  static const List<Color> presets = [
    Color(0xFF38BDF8), // 冰川浅蓝（默认）
    Color(0xFF7DD3FC), // 雾霭天蓝
    Color(0xFF2DD4BF), // 薄荷青
    Color(0xFF60A5FA), // 晴空蓝
    Color(0xFFA78BFA), // 薰衣草紫
    Color(0xFFF472B6), // 樱花粉
    Color(0xFF34D399), // 翡翠绿
    Color(0xFFFB923C), // 琥珀橙
  ];

  static final ValueNotifier<Color> colorNotifier =
      ValueNotifier<Color>(defaultColor);
  static final ValueNotifier<double> opacityNotifier =
      ValueNotifier<double>(defaultOpacity);
  static bool _loaded = false;

  static void ensureLoaded() {
    if (_loaded) return;
    _loaded = true;
    try {
      final hex = bind.mainGetLocalOption(key: _kColorKey).trim();
      if (hex.isNotEmpty) {
        final parsed = int.tryParse(hex, radix: 16);
        if (parsed != null) {
          colorNotifier.value = Color(0xFF000000 | (parsed & 0x00FFFFFF));
        }
      }
      final opStr = bind.mainGetLocalOption(key: _kOpacityKey).trim();
      if (opStr.isNotEmpty) {
        final op = double.tryParse(opStr);
        if (op != null && op >= 0.30 && op <= 1.0) {
          opacityNotifier.value = op;
        }
      }
    } catch (_) {}
  }

  static Future<void> save(Color color, double opacity) async {
    final safeOp = opacity.clamp(0.30, 1.0);
    colorNotifier.value = Color(0xFF000000 | (color.value & 0x00FFFFFF));
    opacityNotifier.value = safeOp;
    try {
      final hex = (color.value & 0x00FFFFFF)
          .toRadixString(16)
          .padLeft(6, '0')
          .toUpperCase();
      await bind.mainSetLocalOption(key: _kColorKey, value: hex);
      await bind.mainSetLocalOption(
          key: _kOpacityKey, value: safeOp.toStringAsFixed(2));
    } catch (_) {}
  }

  static Future<void> reset() => save(defaultColor, defaultOpacity);
}

/// 100% mathematically circular frosted-glass floating orb widget.
class VelaGlassOrb extends StatelessWidget {
  final double size;
  final Color color;
  final double opacity;
  final Widget child;

  const VelaGlassOrb({
    Key? key,
    this.size = 46,
    required this.color,
    this.opacity = VelaOrbStyle.defaultOpacity,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final safeOp = opacity.clamp(0.30, 1.0);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.36 * safeOp),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
          const BoxShadow(
            color: Color(0x28000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(color, Colors.white, 0.28)!.withOpacity(safeOp),
                  color.withOpacity(safeOp),
                ],
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.48),
                width: 1.0,
              ),
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Interactive glass orb color & opacity picker dialog.
Future<void> showVelaOrbColorPickerDialog(BuildContext context) async {
  VelaOrbStyle.ensureLoaded();
  final p = VelaPalette.of(context);
  HSLColor hsl = HSLColor.fromColor(VelaOrbStyle.colorNotifier.value);
  double opacity = VelaOrbStyle.opacityNotifier.value;

  await showDialog<void>(
    context: context,
    barrierColor: Colors.black45,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          final currentColor = hsl.toColor();
          Widget sliderRow(
            String label,
            String valueText,
            double value,
            double min,
            double max,
            Color activeColor,
            ValueChanged<double> onChanged,
          ) {
            return Row(
              children: [
                SizedBox(
                  width: 64,
                  child: Text(
                    label,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(ctx).copyWith(
                      trackHeight: 4,
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 7),
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 14),
                    ),
                    child: Slider(
                      value: value.clamp(min, max),
                      min: min,
                      max: max,
                      activeColor: activeColor,
                      inactiveColor: p.borderMedium,
                      onChanged: onChanged,
                    ),
                  ),
                ),
                SizedBox(
                  width: 42,
                  child: Text(
                    valueText,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            );
          }

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 400,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.borderMedium, width: 1),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x55000000),
                        blurRadius: 28,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.palette_outlined,
                              color: currentColor, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            '悬浮球调色板',
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              setSheetState(() {
                                hsl = HSLColor.fromColor(
                                    VelaOrbStyle.defaultColor);
                                opacity = VelaOrbStyle.defaultOpacity;
                              });
                              VelaOrbStyle.reset();
                            },
                            child: Text(
                              '恢复默认',
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Live dark/light split preview
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          height: 92,
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  color: const Color(0xFF181A20),
                                  alignment: Alignment.center,
                                  child: VelaGlassOrb(
                                    size: 48,
                                    color: currentColor,
                                    opacity: opacity,
                                    child: const VelaLogoMark(
                                      size: 22,
                                      withBadge: false,
                                      sailColor: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  color: const Color(0xFFF2F4F8),
                                  alignment: Alignment.center,
                                  child: VelaGlassOrb(
                                    size: 48,
                                    color: currentColor,
                                    opacity: opacity,
                                    child: const VelaLogoMark(
                                      size: 22,
                                      withBadge: false,
                                      sailColor: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Preset swatches
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 10,
                        runSpacing: 10,
                        children: VelaOrbStyle.presets.map((preset) {
                          final selected =
                              (preset.value & 0x00FFFFFF) ==
                                  (currentColor.value & 0x00FFFFFF);
                          return GestureDetector(
                            onTap: () {
                              setSheetState(() {
                                hsl = HSLColor.fromColor(preset);
                              });
                              VelaOrbStyle.save(preset, opacity);
                            },
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: preset,
                                border: Border.all(
                                  color: selected
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.25),
                                  width: selected ? 2.5 : 1,
                                ),
                                boxShadow: selected
                                    ? [
                                        BoxShadow(
                                          color: preset.withOpacity(0.55),
                                          blurRadius: 8,
                                        )
                                      ]
                                    : null,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      sliderRow(
                        '色相',
                        '${hsl.hue.round()}°',
                        hsl.hue,
                        0,
                        360,
                        currentColor,
                        (v) {
                          setSheetState(() => hsl = hsl.withHue(v));
                          VelaOrbStyle.save(hsl.toColor(), opacity);
                        },
                      ),
                      sliderRow(
                        '饱和度',
                        '${(hsl.saturation * 100).round()}%',
                        hsl.saturation,
                        0.0,
                        1.0,
                        currentColor,
                        (v) {
                          setSheetState(() => hsl = hsl.withSaturation(v));
                          VelaOrbStyle.save(hsl.toColor(), opacity);
                        },
                      ),
                      sliderRow(
                        '明度',
                        '${(hsl.lightness * 100).round()}%',
                        hsl.lightness,
                        0.25,
                        0.85,
                        currentColor,
                        (v) {
                          setSheetState(() => hsl = hsl.withLightness(v));
                          VelaOrbStyle.save(hsl.toColor(), opacity);
                        },
                      ),
                      sliderRow(
                        '玻璃通透',
                        '${(opacity * 100).round()}%',
                        opacity,
                        0.35,
                        1.0,
                        currentColor,
                        (v) {
                          setSheetState(() => opacity = v);
                          VelaOrbStyle.save(hsl.toColor(), opacity);
                        },
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 38,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: currentColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            VelaOrbStyle.save(hsl.toColor(), opacity);
                            Navigator.of(ctx).pop();
                          },
                          child: const Text(
                            '完成并应用',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
