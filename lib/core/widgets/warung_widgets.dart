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

/// Signature status badge ("Berhasil", "Menunggu", "Tunggu QRIS") matching Figma Design System 05,
/// with live waiting rotation/pulse for pending states and pop + stroke-draw animation for success.
class SignatureStatusBadge extends StatefulWidget {
  final bool isSuccess;
  final bool showTrack;
  final bool animate;
  final Color? color;
  final double size;

  const SignatureStatusBadge({
    super.key,
    this.isSuccess = true,
    this.showTrack = false,
    this.animate = true,
    this.color,
    this.size = 68,
  });

  @override
  State<SignatureStatusBadge> createState() => _SignatureStatusBadgeState();
}

class _SignatureStatusBadgeState extends State<SignatureStatusBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.isSuccess ? 900 : 2200),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant SignatureStatusBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSuccess != widget.isSuccess || oldWidget.animate != widget.animate) {
      _ctrl.duration = Duration(milliseconds: widget.isSuccess ? 900 : 2200);
      _syncAnimation(reset: true);
    }
  }

  void _syncAnimation({bool reset = false}) {
    if (!widget.animate) {
      _ctrl.stop();
      _ctrl.value = 1.0;
      return;
    }
    if (widget.isSuccess) {
      if (reset) _ctrl.value = 0.0;
      _ctrl.forward(from: 0.0);
    } else {
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = widget.color ?? (widget.isSuccess ? context.primaryColor : AppColors.amber);
    final lighterColor = Color.lerp(activeColor, Colors.white, 0.18) ?? activeColor;
    final bodySize = widget.size * (54.0 / 68.0);
    final glyphSize = widget.size * (28.0 / 68.0);
    final trackCol = widget.showTrack
        ? (context.isDark ? AppColors.outlineDark : AppColors.outlineLight)
        : null;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = _ctrl.value;

        if (!widget.isSuccess) {
          // Continuous waiting animation: rotating outer arc + breathing pulse + halo ripple
          final arcAngle = widget.animate ? (-2.08 + t * math.pi * 2) : -2.08;
          final breath = widget.animate ? (1.0 + 0.04 * math.sin(t * math.pi * 2)) : 1.0;
          final haloT = widget.animate ? Curves.easeOut.transform((t * 1.15).clamp(0.0, 1.0)) : 0.0;
          final haloScale = 0.92 + 0.34 * haloT;
          final haloAlpha = widget.animate ? (0.30 * (1.0 - haloT)).clamp(0.0, 1.0) : 0.0;
          final clockTilt = widget.animate ? (0.06 * math.sin(t * math.pi * 4)) : 0.0;

          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (haloAlpha > 0.01)
                  Transform.scale(
                    scale: haloScale,
                    child: Container(
                      width: bodySize,
                      height: bodySize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: activeColor.withValues(alpha: haloAlpha),
                          width: 2.2,
                        ),
                      ),
                    ),
                  ),
                CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _ArcRingPainter(
                    color: activeColor,
                    trackColor: trackCol,
                    startAngle: arcAngle,
                    sweepFraction: 1.0,
                  ),
                ),
                Transform.scale(
                  scale: breath,
                  child: Container(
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
                          color: activeColor.withValues(alpha: 0.26),
                          blurRadius: 10 + 3 * (breath - 1.0) * 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Transform.rotate(
                      angle: clockTilt,
                      child: FigmaIcon(
                        FigmaIcons.sigClock,
                        color: Colors.white,
                        size: glyphSize,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Success celebration animation: pop-in circle + arc sweep + confirmation halo + stroke-drawn check
        final bodyT = Curves.easeOutBack.transform((t / 0.52).clamp(0.0, 1.0));
        final bodyScale = widget.animate ? (0.45 + 0.55 * bodyT) : 1.0;
        final arcT = Curves.easeOutCubic.transform(((t - 0.08) / 0.72).clamp(0.0, 1.0));
        final arcAngle = -2.08 - (1.0 - arcT) * 0.9;
        final checkT = Curves.easeOutCubic.transform(((t - 0.28) / 0.58).clamp(0.0, 1.0));
        final haloT = Curves.easeOut.transform(((t - 0.14) / 0.76).clamp(0.0, 1.0));
        final haloScale = 0.88 + 0.42 * haloT;
        final haloAlpha = widget.animate ? (0.36 * (1.0 - haloT)).clamp(0.0, 1.0) : 0.0;

        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (haloAlpha > 0.01)
                Transform.scale(
                  scale: haloScale,
                  child: Container(
                    width: bodySize,
                    height: bodySize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: activeColor.withValues(alpha: haloAlpha),
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _ArcRingPainter(
                  color: activeColor,
                  trackColor: trackCol,
                  startAngle: arcAngle,
                  sweepFraction: widget.animate ? arcT : 1.0,
                ),
              ),
              Transform.scale(
                scale: bodyScale.clamp(0.0, 1.15),
                child: Container(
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
                  child: CustomPaint(
                    size: Size(glyphSize, glyphSize),
                    painter: _AnimatedSigCheckPainter(
                      progress: widget.animate ? checkT : 1.0,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnimatedSigCheckPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _AnimatedSigCheckPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01) return;
    final sx = size.width / 28.0;
    final sy = size.height / 28.0;

    final fullPath = Path()
      ..moveTo(6.5625 * sx, 14.4375 * sy)
      ..lineTo(11.55 * sx, 19.425 * sy)
      ..lineTo(21.4375 * sx, 9.1875 * sy);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.15 * sx
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (progress >= 0.999) {
      canvas.drawPath(fullPath, paint);
      return;
    }

    for (final metric in fullPath.computeMetrics()) {
      final partial = metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0));
      canvas.drawPath(partial, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedSigCheckPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _ArcRingPainter extends CustomPainter {
  final Color color;
  final Color? trackColor;
  final double startAngle;
  final double sweepFraction;

  const _ArcRingPainter({
    required this.color,
    this.trackColor,
    this.startAngle = -2.08,
    this.sweepFraction = 1.0,
  });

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

    if (sweepFraction <= 0.01) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, math.pi * 1.50 * sweepFraction.clamp(0.0, 1.0), false, paint);
  }

  @override
  bool shouldRepaint(covariant _ArcRingPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.startAngle != startAngle ||
      oldDelegate.sweepFraction != sweepFraction;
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
