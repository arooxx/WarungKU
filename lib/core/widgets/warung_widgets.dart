import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'figma_icon.dart';

/// Displays the official Figma Design System "WarungKU" wordmark.
class WarungWordmark extends StatelessWidget {
  final double fontSize;
  const WarungWordmark({super.key, this.fontSize = 22});

  @override
  Widget build(BuildContext context) {
    final fallback = Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
          height: 1.0,
        ),
        children: [
          TextSpan(text: 'Warung', style: TextStyle(color: context.textMain)),
          const TextSpan(text: 'KU', style: TextStyle(color: AppColors.brandGreen)),
        ],
      ),
      maxLines: 1,
    );

    if (context.isDark) return fallback;

    return Image.asset(
      'assets/images/brand/logo-warungku-wordmark-hd.png',
      height: fontSize * 1.04,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

class WarungBrandMark extends StatelessWidget {
  final double iconSize;
  final double wordmarkWidth;
  final bool showWordmark;
  final String? subtitle;

  const WarungBrandMark({
    super.key,
    this.iconSize = 36,
    this.wordmarkWidth = 108,
    this.showWordmark = true,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(iconSize * 0.24),
          child: Image.asset(
            'assets/images/brand/logo-warungku-icon-512.png',
            width: iconSize,
            height: iconSize,
            fit: BoxFit.cover,
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: WarungWordmark(fontSize: iconSize * 0.56),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: context.textMuted, fontWeight: FontWeight.w500),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Signature Cobalt Blue status badge ("Berhasil", "Menunggu", "Tunggu QRIS") matching Figma Design System 05.
class SignatureStatusBadge extends StatelessWidget {
  final bool isSuccess;
  final bool showTrack;
  final Color? color;
  final double size;

  const SignatureStatusBadge({
    super.key,
    this.isSuccess = true,
    this.showTrack = false,
    this.color,
    this.size = 68,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? (isSuccess ? context.primaryColor : AppColors.amber);
    final lighterColor = Color.lerp(activeColor, Colors.white, 0.18) ?? activeColor;
    final bodySize = size * (54.0 / 68.0);
    final glyphSize = size * (28.0 / 68.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _ArcRingPainter(
              color: activeColor,
              trackColor: showTrack
                  ? (context.isDark ? AppColors.outlineDark : AppColors.outlineLight)
                  : null,
            ),
          ),
          Container(
            width: bodySize,
            height: bodySize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [lighterColor, activeColor],
              ),
              boxShadow: [
                BoxShadow(
                  color: activeColor.withValues(alpha: 0.24),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FigmaIcon(
              isSuccess ? FigmaIcons.sigCheck : FigmaIcons.sigClock,
              color: Colors.white,
              size: glyphSize,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcRingPainter extends CustomPainter {
  final Color color;
  final Color? trackColor;
  const _ArcRingPainter({required this.color, this.trackColor});

  @override
  void paint(Canvas canvas, Size size) {
    final strokeW = (size.width * (2.72 / 68.0)).clamp(2.2, 4.0);
    final inset = strokeW / 2;
    final rect = Rect.fromLTWH(inset, inset, size.width - strokeW, size.height - strokeW);

    if (trackColor != null) {
      final trackPaint = Paint()
        ..color = trackColor!
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW;
      canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -2.08, math.pi * 1.50, false, paint);
  }

  @override
  bool shouldRepaint(covariant _ArcRingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.trackColor != trackColor;
}

class StatusPill extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;
  final Color? borderColor;

  const StatusPill({
    super.key,
    required this.label,
    required this.bgColor,
    required this.textColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
