import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/store_scope.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final VoidCallback onBackLogin;
  const ForgotPasswordScreen({super.key, required this.onBackLogin});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _userCtrl = TextEditingController(text: 'uung');
  final _waCtrl = TextEditingController(text: '0812-3456-7890');
  bool _sent = false;

  @override
  void dispose() {
    _userCtrl.dispose();
    _waCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return Scaffold(
      backgroundColor: context.pageBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: context.outlineCol),
                    ),
                    child: Image.asset('assets/images/brand/logo-warungku-icon-512.png', width: 48, height: 48),
                  ),
                  const SizedBox(height: 10),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                      children: [
                        TextSpan(text: 'Warung', style: TextStyle(color: context.textMain)),
                        const TextSpan(text: 'KU', style: TextStyle(color: AppColors.brandGreen)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Pemulihan akun ${store.storeInfo.name}', style: TextStyle(fontSize: 12.5, color: context.textMuted)),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: context.outlineCol),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Atur Ulang Password',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.textMain),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Masukkan username & nomor WhatsApp terdaftar untuk verifikasi.',
                          style: TextStyle(fontSize: 12.5, color: context.textMuted),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text('Username Akun', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textMain)),
                        const SizedBox(height: 6),
                        TextField(controller: _userCtrl),
                        const SizedBox(height: 12),
                        Text('No. WhatsApp Terdaftar', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textMain)),
                        const SizedBox(height: 6),
                        TextField(controller: _waCtrl, keyboardType: TextInputType.phone),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: AppColors.amberSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.amberBorder),
                          ),
                          child: const Text(
                            'Pegawai juga bisa minta reset langsung oleh Pemilik di menu Manajemen Pegawai.',
                            style: TextStyle(fontSize: 11.5, color: AppColors.amberDark, fontWeight: FontWeight.w500),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            if (_userCtrl.text.trim().isEmpty || _waCtrl.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Username dan nomor WhatsApp wajib diisi')),
                              );
                              return;
                            }
                            setState(() => _sent = true);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Kode verifikasi dikirim ke WhatsApp ${_waCtrl.text.trim()}'),
                                backgroundColor: context.primaryColor,
                              ),
                            );
                          },
                          child: Text(_sent ? 'Kode Terkirim — Kirim Ulang' : 'Kirim Kode Verifikasi'),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: widget.onBackLogin,
                          child: Text(
                            '← Kembali ke Login',
                            style: TextStyle(fontWeight: FontWeight.w600, color: context.primaryColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
