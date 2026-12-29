import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_icon.dart';
import '../../core/widgets/store_scope.dart';
import '../../data/models/user_employee.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final VoidCallback onGoRegister;
  final VoidCallback onGoForgotPassword;

  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onGoRegister,
    required this.onGoForgotPassword,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController(text: 'uung');
  final _passCtrl = TextEditingController(text: 'warungku123');
  bool _obscure = true;
  bool _rememberMe = true;
  UserRole _quickRole = UserRole.pemilik;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final store = StoreScope.read(context);
    final raw = _userCtrl.text.trim();
    final pass = _passCtrl.text;

    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username wajib diisi')),
      );
      return;
    }
    if (pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password wajib diisi')),
      );
      return;
    }

    final cleanUser = raw.replaceFirst(RegExp(r'^@'), '').toLowerCase();
    final matchedEmployee = store.findEmployeeByUsername(cleanUser);

    if (matchedEmployee != null) {
      if (matchedEmployee.status == AccountStatus.menunggu) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Akun ${matchedEmployee.name} masih menunggu persetujuan pemilik.'),
            backgroundColor: AppColors.amberDark,
          ),
        );
        return;
      }
      if (matchedEmployee.status == AccountStatus.nonaktif) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Akun ${matchedEmployee.name} sedang dinonaktifkan oleh pemilik.'),
            backgroundColor: AppColors.red,
          ),
        );
        return;
      }
      if (pass != matchedEmployee.password) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password kasir tidak sesuai'),
            backgroundColor: AppColors.red,
          ),
        );
        return;
      }
      store.loginAs(
        role: UserRole.pegawai,
        name: matchedEmployee.name,
        username: matchedEmployee.username.replaceFirst(RegExp(r'^@'), ''),
      );
      widget.onLoginSuccess();
      return;
    }

    final isKasir = cleanUser.contains('muslim') ||
        cleanUser.contains('kasir') ||
        _quickRole == UserRole.pegawai;

    if (isKasir) {
      store.loginAs(
        role: UserRole.pegawai,
        name: raw == 'uung' ? 'Muslim' : raw,
        username: cleanUser == 'uung' ? 'muslim' : cleanUser,
      );
    } else {
      if (pass != store.ownerPassword) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password pemilik tidak sesuai'),
            backgroundColor: AppColors.red,
          ),
        );
        return;
      }
      store.loginAs(
        role: UserRole.pemilik,
        name: cleanUser == 'uung' ? 'Uung Suhanan' : raw,
        username: cleanUser,
      );
    }
    widget.onLoginSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 600;

    return Scaffold(
      backgroundColor: context.pageBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isWide) ...[
                    _BrandHeader(storeName: store.storeInfo.name),
                    const SizedBox(height: 22),
                  ],
                  Container(
                    padding: EdgeInsets.all(isWide ? 30 : 22),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: context.outlineCol),
                      boxShadow: context.isDark
                          ? []
                          : [
                              BoxShadow(
                                color: AppColors.navy.withValues(alpha: 0.05),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isWide) ...[
                          _BrandHeader(storeName: store.storeInfo.name),
                          const SizedBox(height: 24),
                        ],
                        // Quick role selector for instant demo
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: context.inputBg,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: context.outlineCol),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _RoleChip(
                                  label: 'Pemilik (Uung)',
                                  selected: _quickRole == UserRole.pemilik,
                                  onTap: () => setState(() {
                                    _quickRole = UserRole.pemilik;
                                    _userCtrl.text = 'uung';
                                  }),
                                ),
                              ),
                              Expanded(
                                child: _RoleChip(
                                  label: 'Kasir (Muslim)',
                                  selected: _quickRole == UserRole.pegawai,
                                  onTap: () => setState(() {
                                    _quickRole = UserRole.pegawai;
                                    _userCtrl.text = 'muslim';
                                  }),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text('Username', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textMain)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _userCtrl,
                          decoration: const InputDecoration(
                            prefixIcon: Center(widthFactor: 1, child: FigmaIcon(FigmaIcons.person, size: 19)),
                            hintText: 'Masukkan username',
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text('Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textMain)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            prefixIcon: const Center(widthFactor: 1, child: FigmaIcon(FigmaIcons.lock, size: 19)),
                            hintText: 'Masukkan password',
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _obscure = !_obscure),
                              icon: FigmaIcon(
                                _obscure ? FigmaIcons.eye : FigmaIcons.eyeOff,
                                size: 19,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(() => _rememberMe = !_rememberMe),
                                borderRadius: BorderRadius.circular(6),
                                child: Row(
                                  children: [
                                    FigmaIcon(
                                      _rememberMe ? FigmaIcons.checkCircle : FigmaIcons.circleUnchecked,
                                      size: 18,
                                      color: _rememberMe ? context.primaryColor : context.textMuted,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Ingat saya selama 30 hari',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 12.5, color: context.textMain),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: widget.onGoForgotPassword,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Lupa password?',
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.primaryColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          onPressed: _submit,
                          icon: const FigmaIcon(FigmaIcons.login, size: 18),
                          label: const Text('Masuk'),
                        ),
                        const SizedBox(height: 18),
                        Divider(color: context.outlineCol),
                        const SizedBox(height: 14),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text('Belum punya akun warung? ', style: TextStyle(fontSize: 13, color: context.textMuted)),
                            GestureDetector(
                              onTap: widget.onGoRegister,
                              child: Text(
                                'Daftar di sini',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.primaryColor),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'WarungKU POS · Aplikasi Kasir UMKM Indonesia',
                    style: TextStyle(fontSize: 12, color: context.textMuted),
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

class _BrandHeader extends StatelessWidget {
  final String storeName;
  const _BrandHeader({required this.storeName});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.outlineCol),
          ),
          child: Image.asset(
            'assets/images/brand/logo-warungku-icon-512.png',
            width: 52,
            height: 52,
          ),
        ),
        const SizedBox(height: 12),
        RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: -0.5),
            children: [
              TextSpan(text: 'Warung', style: TextStyle(color: context.textMain)),
              const TextSpan(text: 'KU', style: TextStyle(color: AppColors.brandGreen)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Masuk ke kasir & kelola $storeName',
          style: TextStyle(fontSize: 13, color: context.textMuted),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _RoleChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? context.cardBg : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected && !context.isDark
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4)]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? context.primaryColor : context.textMuted,
          ),
        ),
      ),
    );
  }
}
