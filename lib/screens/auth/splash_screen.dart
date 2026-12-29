import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;
  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int _stage = 0; // 0: Splash 1 (Biru Ikon), 1: Splash 2 (Memuat), 2: Splash 3 (Siap)
  Timer? _t1;
  Timer? _t2;
  Timer? _t3;

  @override
  void initState() {
    super.initState();
    _t1 = Timer(const Duration(milliseconds: 750), () {
      if (mounted) setState(() => _stage = 1);
    });
    _t2 = Timer(const Duration(milliseconds: 1550), () {
      if (mounted) setState(() => _stage = 2);
    });
    _t3 = Timer(const Duration(milliseconds: 2250), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _t1?.cancel();
    _t2?.cancel();
    _t3?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 720;
    final isBlueStage = _stage == 0;
    final progress = _stage == 0 ? 0.0 : (_stage == 1 ? 0.62 : 1.0);
    final isReady = _stage >= 2;
    final statusLabel = isReady ? 'Siap digunakan' : 'Memuat data Warung Berkah...';

    final primary = context.primaryColor;
    final bgColor = isBlueStage ? primary : Colors.white;
    final ringColor = isBlueStage
        ? Colors.white.withValues(alpha: 0.14)
        : primary.withValues(alpha: 0.09);

    final outerRing = isWide ? 560.0 : 340.0;
    final innerRing = isWide ? 410.0 : 250.0;
    final cardSize = isWide ? 124.0 : 104.0;
    final iconSize = isWide ? 72.0 : 62.0;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        color: bgColor,
        child: Stack(
          children: [
            // Double concentric thin rings — top right & bottom left (Figma Splash 1-3)
            Positioned(
              top: -outerRing * 0.42,
              right: -outerRing * 0.36,
              child: _ConcentricRings(outerSize: outerRing, innerSize: innerRing, color: ringColor),
            ),
            Positioned(
              bottom: -outerRing * 0.42,
              left: -outerRing * 0.38,
              child: _ConcentricRings(outerSize: outerRing, innerSize: innerRing, color: ringColor),
            ),
            Center(
              child: GestureDetector(
                onTap: widget.onFinished,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      width: cardSize,
                      height: cardSize,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(isWide ? 28 : 26),
                        border: isBlueStage ? null : Border.all(color: AppColors.outlineLight),
                        boxShadow: [
                          BoxShadow(
                            color: isBlueStage
                                ? Colors.black.withValues(alpha: 0.14)
                                : AppColors.navy.withValues(alpha: 0.05),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/images/brand/logo-warungku-icon-512.png',
                        width: iconSize,
                        height: iconSize,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                    if (!isBlueStage) ...[
                      SizedBox(height: isWide ? 22 : 20),
                      Image.asset(
                        'assets/images/brand/logo-warungku-wordmark-hd.png',
                        height: isWide ? 31 : 28,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.medium,
                        errorBuilder: (_, _, _) => RichText(
                          text: const TextSpan(
                            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.6),
                            children: [
                              TextSpan(text: 'Warung', style: TextStyle(color: AppColors.navy)),
                              TextSpan(text: 'KU', style: TextStyle(color: AppColors.brandGreen)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Aplikasi Kasir & Manajemen Stok UMKM',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isWide ? 14 : 13,
                          color: AppColors.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: isWide ? 240 : 216,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0.18, end: progress),
                            duration: const Duration(milliseconds: 420),
                            builder: (_, val, _) => LinearProgressIndicator(
                              value: val,
                              minHeight: 7,
                              backgroundColor: AppColors.subtleLight,
                              valueColor: AlwaysStoppedAnimation<Color>(primary),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 11),
                      Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: isReady ? primary : AppColors.muted,
                          fontWeight: isReady ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConcentricRings extends StatelessWidget {
  final double outerSize;
  final double innerSize;
  final Color color;

  const _ConcentricRings({
    required this.outerSize,
    required this.innerSize,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: outerSize,
      height: outerSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: outerSize,
            height: outerSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 1.5),
            ),
          ),
          Container(
            width: innerSize,
            height: innerSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
