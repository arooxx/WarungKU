import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_icon.dart';
import '../../core/widgets/store_scope.dart';
import '../../data/models/user_employee.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback onOwnerSuccess;
  final VoidCallback onStaffPending;
  final VoidCallback onBackLogin;

  const RegisterScreen({
    super.key,
    required this.onOwnerSuccess,
    required this.onStaffPending,
    required this.onBackLogin,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _isOwnerTab = true;
  final _nameCtrl = TextEditingController(text: 'Uung Suhanan');
  final _storeCtrl = TextEditingController(text: 'Warung Berkah');
  final _userCtrl = TextEditingController(text: 'uung');
  final _passCtrl = TextEditingController(text: '123456');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _storeCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _switchTab(bool owner) {
    setState(() {
      _isOwnerTab = owner;
      if (owner) {
        _nameCtrl.text = 'Uung Suhanan';
        _userCtrl.text = 'uung';
      } else {
        _nameCtrl.text = 'Rizky Pratama';
        _userCtrl.text = 'rizky_kasir';
      }
    });
  }

  void _submit() {
    final store = StoreScope.read(context);
    final name = _nameCtrl.text.trim();
    final storeName = _storeCtrl.text.trim();
    final user = _userCtrl.text.trim().replaceFirst(RegExp(r'^@'), '');
    final pass = _passCtrl.text;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama lengkap wajib diisi')),
      );
      return;
    }
    if (_isOwnerTab && storeName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama warung wajib diisi')),
      );
      return;
    }
    if (user.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username wajib diisi')),
      );
      return;
    }
    if (pass.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password minimal 4 karakter')),
      );
      return;
    }

    if (_isOwnerTab) {
      store.loginAs(
        role: UserRole.pemilik,
        name: name,
        username: user,
      );
      store.setOwnerPassword(pass);
      store.updateStoreInfo(store.storeInfo.copyWith(name: storeName));
      widget.onOwnerSuccess();
    } else {
      if (user.toLowerCase() == 'uung' || store.findEmployeeByUsername(user) != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Username @$user sudah terdaftar. Gunakan username lain.')),
        );
        return;
      }
      store.addPendingEmployee(
        name: name,
        username: user,
        password: pass,
      );
      widget.onStaffPending();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    return Scaffold(
      backgroundColor: context.pageBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: EdgeInsets.all(isWide ? 28 : 20),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: context.outlineCol),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset('assets/images/brand/logo-warungku-icon-512.png', width: 34, height: 34),
                          const SizedBox(width: 8),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                              children: [
                                TextSpan(text: 'Warung', style: TextStyle(color: context.textMain)),
                                const TextSpan(text: 'KU', style: TextStyle(color: AppColors.brandGreen)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Daftar Akun WarungKU',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.textMain),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pilih peran akun untuk mulai menggunakan kasir',
                      style: TextStyle(fontSize: 12.5, color: context.textMuted),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: context.inputBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: context.outlineCol),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SegBtn(
                              label: 'Pemilik Warung',
                              selected: _isOwnerTab,
                              onTap: () => _switchTab(true),
                            ),
                          ),
                          Expanded(
                            child: _SegBtn(
                              label: 'Pegawai / Kasir',
                              selected: !_isOwnerTab,
                              onTap: () => _switchTab(false),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Nama Lengkap', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textMain)),
                    const SizedBox(height: 6),
                    TextField(controller: _nameCtrl),
                    if (_isOwnerTab) ...[
                      const SizedBox(height: 12),
                      Text('Nama Warung', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textMain)),
                      const SizedBox(height: 6),
                      TextField(controller: _storeCtrl),
                    ],
                    const SizedBox(height: 12),
                    Text('Username', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textMain)),
                    const SizedBox(height: 6),
                    TextField(controller: _userCtrl),
                    const SizedBox(height: 12),
                    Text('Password', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textMain)),
                    const SizedBox(height: 6),
                    TextField(controller: _passCtrl, obscureText: true),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _isOwnerTab ? AppColors.cobaltSoft : AppColors.amberSoft,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: _isOwnerTab ? AppColors.cobaltBorder : AppColors.amberBorder),
                      ),
                      child: Row(
                        children: [
                          FigmaIcon(
                            _isOwnerTab ? FigmaIcons.shieldCheck : FigmaIcons.info,
                            size: 18,
                            color: _isOwnerTab ? AppColors.cobalt : AppColors.amberDark,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _isOwnerTab
                                  ? 'Akun pemilik langsung aktif dan memiliki akses penuh mengelola kasir, stok, HPP, laba, serta pegawai.'
                                  : 'Akun pegawai baru akan menunggu persetujuan pemilik Warung Berkah sebelum dapat digunakan.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: _isOwnerTab ? AppColors.cobalt : AppColors.amberDark,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: _submit,
                      child: Text(_isOwnerTab ? 'Buat Akun Pemilik' : 'Buat Akun'),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('Sudah punya akun? ', style: TextStyle(fontSize: 12.5, color: context.textMuted)),
                        GestureDetector(
                          onTap: widget.onBackLogin,
                          child: Text(
                            'Login di sini',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: context.primaryColor),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SegBtn({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? context.cardBg : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? context.textMain : context.textMuted,
          ),
        ),
      ),
    );
  }
}
