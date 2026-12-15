import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Commercial Luxury Obsidian & Alabaster Design Tokens for SBD Crew
class SbdColors {
  // Light Mode (Sunlight-Readable Field)
  static const canvasLight = Color(0xFFF4F5F7);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const borderLight = Color(0xFFE2E8F0);
  static const obsidian = Color(0xFF0F172A);
  static const mutedLight = Color(0xFF64748B);

  // Dark Mode (Night / Cab)
  static const canvasDark = Color(0xFF0B1120);
  static const surfaceDark = Color(0xFF111827);
  static const borderDark = Color(0xFF1F2937);
  static const textDark = Color(0xFFF8FAFC);
  static const mutedDark = Color(0xFF94A3B8);

  // Signature Commercial Accents
  static const emerald = Color(0xFF059669);
  static const emeraldSoft = Color(0xFFDCFCE7);
  static const emeraldDark = Color(0xFF065F46);

  static const cobalt = Color(0xFF2563EB);
  static const cobaltDark = Color(0xFF1E3A8A);
  static const cobaltSoft = Color(0xFFEFF6FF);

  static const gold = Color(0xFFD97706);
  static const goldSoft = Color(0xFFFEF3C7);
  static const goldDark = Color(0xFF92400E);

  static const crimson = Color(0xFFDC2626);
  static const crimsonSoft = Color(0xFFFEF2F2);
  static const crimsonDark = Color(0xFF991B1B);

  static const purple = Color(0xFF7E22CE);
  static const purpleSoft = Color(0xFFF3E8FF);
}

class SbdTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: SbdColors.canvasLight,
      colorScheme: const ColorScheme.light(
        primary: SbdColors.cobalt,
        secondary: SbdColors.emerald,
        error: SbdColors.crimson,
        surface: SbdColors.surfaceLight,
        onSurface: SbdColors.obsidian,
      ),
      cardTheme: CardThemeData(
        color: SbdColors.surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: SbdColors.borderLight, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SbdColors.canvasLight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SbdColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SbdColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SbdColors.cobalt, width: 1.8),
        ),
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: SbdColors.canvasDark,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF3B82F6),
        secondary: Color(0xFF10B981),
        error: Color(0xFFEF4444),
        surface: SbdColors.surfaceDark,
        onSurface: SbdColors.textDark,
      ),
      cardTheme: CardThemeData(
        color: SbdColors.surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: SbdColors.borderDark, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SbdColors.canvasDark,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SbdColors.borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SbdColors.borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.8),
        ),
      ),
    );
  }
}

enum BigButtonTone { emerald, cobalt, gold, obsidian, crimson }

/// Signature 62pt/dp "One Big Button" with tactile haptic feedback
class SbdBigButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final IconData? trailingIcon;
  final BigButtonTone tone;
  final VoidCallback? onPressed;

  const SbdBigButton({
    super.key,
    required this.label,
    this.icon,
    this.trailingIcon,
    this.tone = BigButtonTone.emerald,
    this.onPressed,
  });

  Color get _bg {
    switch (tone) {
      case BigButtonTone.emerald:
        return SbdColors.emerald;
      case BigButtonTone.cobalt:
        return SbdColors.cobalt;
      case BigButtonTone.gold:
        return SbdColors.gold;
      case BigButtonTone.obsidian:
        return SbdColors.obsidian;
      case BigButtonTone.crimson:
        return SbdColors.crimson;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 62,
      child: ElevatedButton(
        onPressed: onPressed == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                onPressed!();
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: _bg,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: _bg.withOpacity(0.32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 22),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 8),
              Icon(trailingIcon, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}

/// Executive Circular Progress Ring used on Home & End-of-Day screens
class SbdProgressRing extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final double size;
  final Color color;
  final Color? textColor;

  const SbdProgressRing({
    super.key,
    required this.progress,
    this.size = 76,
    this.color = SbdColors.emerald,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (progress.clamp(0.0, 1.0) * 100).round();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _RingPainter(
              progress: progress.clamp(0.0, 1.0),
              activeColor: color,
              trackColor: isDark ? SbdColors.borderDark : const Color(0xFFE2E8F0),
            ),
          ),
          Text(
            '$pct%',
            style: TextStyle(
              fontSize: size * 0.24,
              fontWeight: FontWeight.w800,
              color: textColor ?? (isDark ? Colors.white : SbdColors.obsidian),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  _RingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 7.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - stroke) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.activeColor != activeColor;
}

/// High-contrast 60pt/dp tappable checklist row
class SbdCheckRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool checked;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final VoidCallback? onTap;

  const SbdCheckRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.checked,
    this.leadingIcon,
    this.trailingIcon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = checked
        ? (isDark ? SbdColors.emeraldDark.withOpacity(0.32) : SbdColors.emeraldSoft)
        : (isDark ? SbdColors.surfaceDark : SbdColors.surfaceLight);
    final border = checked
        ? SbdColors.emerald
        : (isDark ? SbdColors.borderDark : SbdColors.borderLight);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap!();
                },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border, width: checked ? 1.8 : 1.1),
            ),
            child: Row(
              children: [
                if (leadingIcon != null) ...[
                  Icon(
                    leadingIcon,
                    size: 22,
                    color: checked
                        ? SbdColors.emerald
                        : (isDark ? SbdColors.mutedDark : SbdColors.mutedLight),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: checked
                              ? (isDark ? Colors.white : SbdColors.emeraldDark)
                              : (isDark ? Colors.white : SbdColors.obsidian),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: checked
                              ? (isDark ? const Color(0xFFA7F3D0) : SbdColors.emeraldDark)
                              : (isDark ? SbdColors.mutedDark : SbdColors.mutedLight),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: checked ? SbdColors.emerald : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: checked ? SbdColors.emerald : const Color(0xFF94A3B8),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    checked
                        ? Icons.check_rounded
                        : (trailingIcon ?? Icons.circle_outlined),
                    size: checked ? 20 : 17,
                    color: checked
                        ? Colors.white
                        : (trailingIcon != null
                            ? SbdColors.cobalt
                            : Colors.transparent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Refined status pill badge
class SbdBadge extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final IconData? icon;

  const SbdBadge({
    super.key,
    required this.text,
    required this.bg,
    required this.fg,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
