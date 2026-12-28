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
  int _stage = 0; // 0: Ikon (Biru di Mobile, Putih di Desktop), 1: Memuat, 2: Siap
  Timer? _t1;
  Timer? _t2;
  Timer? _t3;

  @override
  void initState() {
    super.initState();
    _t1 = Timer(const Duration(milliseconds: 850), () {
      if (mounted) setState(() => _stage = 1);
    });
    _t2 = Timer(const Duration(milliseconds: 1550), () {
      if (mounted) setState(() => _stage = 2);
    });
    _t3 = Timer(const Duration(milliseconds: 2150), () {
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
    final isBlueStage = !isWide && _stage == 0;
    final progress = _stage == 0 ? 0.25 : (_stage == 1 ? 0.65 : 1.0);
    final statusLabel = _stage == 1 ? 'Memuat data Warung Berkah...' : 'Siap digunakan';

    final bgColor = isBlueStage ? context.primaryColor : Colors.white;
    final ringColor = isBlueStage
        ? Colors.white.withValues(alpha: 0.12)
        : context.primaryColor.withValues(alpha: 0.05);

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        color: bgColor,
        child: Stack(
          children: [
            Positioned(
              top: -130,
              right: -130,
              child: _DecorRing(size: 360, color: ringColor),
            ),
            Positioned(
              bottom: -150,
              left: -150,
              child: _DecorRing(size: 380, color: ringColor),
            ),
            Center(
              child: GestureDetector(
                onTap: widget.onFinished,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: EdgeInsets.all(isBlueStage ? 18 : 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(isBlueStage ? 28 : 24),
                        border: isBlueStage ? null : Border.all(color: AppColors.outlineLight),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isBlueStage ? 0.12 : 0.05),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/brand/logo-warungku-icon-512.png',
                        width: isBlueStage ? 72 : 66,
                        height: isBlueStage ? 72 : 66,
                      ),
                    ),
                    if (!isBlueStage) ...[
                      const SizedBox(height: 18),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.6),
                          children: [
                            TextSpan(text: 'Warung', style: TextStyle(color: AppColors.navy)),
                            TextSpan(text: 'KU', style: TextStyle(color: AppColors.brandGreen)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isWide ? 'Aplikasi Kasir & Manajemen Stok UMKM' : 'Kasir Praktis untuk Warung Indonesia',
                        style: const TextStyle(fontSize: 13.5, color: AppColors.muted, fontWeight: FontWeight.w500),
                      ),
                      if (_stage >= 1) ...[
                        const SizedBox(height: 28),
                        SizedBox(
                          width: 210,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0.25, end: progress),
                              duration: const Duration(milliseconds: 420),
                              builder: (_, val, _) => LinearProgressIndicator(
                                value: val,
                                minHeight: 6,
                                backgroundColor: AppColors.subtleLight,
                                valueColor: AlwaysStoppedAnimation<Color>(context.primaryColor),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          statusLabel,
                          style: const TextStyle(fontSize: 12.5, color: AppColors.muted, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            if (!isBlueStage)
              Positioned(
                left: 0,
                right: 0,
                bottom: 24,
                child: Center(
                  child: Text(
                    isWide ? 'WarungKU POS · Versi Desktop' : 'WarungKU POS · Versi Mobile',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.mutedLight, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DecorRing extends StatelessWidget {
  final double size;
  final Color color;
  const _DecorRing({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 22),
      ),
    );
  }
}
