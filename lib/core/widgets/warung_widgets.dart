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

/// Signature Cobalt Blue status badge (or Amber waiting clock) with curved outer arc
class SignatureStatusBadge extends StatelessWidget {
  final bool isSuccess;
  final Color? color;
  final double size;

  const SignatureStatusBadge({
    super.key,
    this.isSuccess = true,
    this.color,
    this.size = 76,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? (isSuccess ? context.primaryColor : AppColors.amber);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _ArcRingPainter(activeColor),
          ),
          Container(
            width: size * 0.78,
            height: size * 0.78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  activeColor.withValues(alpha: 0.88),
                  activeColor,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: activeColor.withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FigmaIcon(
              isSuccess ? FigmaIcons.sigCheck : FigmaIcons.sigClock,
              color: Colors.white,
              size: size * 0.42,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcRingPainter extends CustomPainter {
  final Color color;
  _ArcRingPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    canvas.drawArc(rect, -2.05, math.pi * 1.48, false, paint);
  }

  @override
  bool shouldRepaint(covariant _ArcRingPainter oldDelegate) => oldDelegate.color != color;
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
