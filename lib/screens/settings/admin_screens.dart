import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/figma_icon.dart';
import '../../core/widgets/store_scope.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/user_employee.dart';

class EmployeesScreen extends StatelessWidget {
  const EmployeesScreen({super.key});

  Future<void> _showAddEmployeeDialog(BuildContext context) async {
    final store = StoreScope.read(context);
    final nameCtrl = TextEditingController();
    final userCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final passCtrl = TextEditingController(text: 'warungku123');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Kasir Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: userCtrl,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'No. WhatsApp (Opsional)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password Awal'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final n = nameCtrl.text.trim();
              final u = userCtrl.text.trim().replaceFirst(RegExp(r'^@'), '');
              final p = passCtrl.text;
              if (n.isEmpty || u.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nama dan username wajib diisi')),
                );
                return;
              }
              if (p.length < 4) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password minimal 4 karakter')),
                );
                return;
              }
              if (u.toLowerCase() == 'uung' || store.findEmployeeByUsername(u) != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Username @$u sudah terdaftar')),
                );
                return;
              }
              store.addEmployeeDirect(name: n, username: u, phone: phoneCtrl.text, password: p);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Akun kasir $n berhasil ditambahkan!')),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    userCtrl.dispose();
    phoneCtrl.dispose();
    passCtrl.dispose();
  }

  Future<void> _confirmRejectAndDelete(BuildContext context, Employee e) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tolak & Hapus Akun?'),
        content: Text('Permintaan akun kasir ${e.name} (${e.username}) akan ditolak dan dihapus permanen dari daftar.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      StoreScope.read(context).removeEmployee(e.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Akun ${e.name} ditolak dan telah dihapus.')),
      );
    }
  }

  Future<void> _showEmployeeDetail(BuildContext context, Employee e) async {
    final store = StoreScope.read(context);
    final txCount = store.transactionCountForCashier(e.name);
    final isWait = e.status == AccountStatus.menunggu;
    final isAct = e.status == AccountStatus.aktif;

    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: context.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    UserAvatar(
                      name: e.name,
                      avatarBase64: e.avatarBase64,
                      radius: 26,
                      backgroundColor: context.primaryColor,
                      fontSize: 16,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: context.textMain)),
                          Text('${e.username} · ${e.roleLabel}', style: TextStyle(fontSize: 12.5, color: context.textMuted)),
                        ],
                      ),
                    ),
                    StatusPill(
                      label: isWait ? 'Menunggu' : (isAct ? 'Aktif' : 'Nonaktif'),
                      bgColor: isWait ? AppColors.amberSoft : (isAct ? AppColors.greenSoft : AppColors.redSoft),
                      textColor: isWait ? AppColors.amberDark : (isAct ? AppColors.greenDark : AppColors.red),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.inputBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.outlineCol),
                  ),
                  child: Column(
                    children: [
                      _DetailRow(label: 'ID Akun', value: e.id),
                      Divider(height: 18, color: context.outlineCol),
                      _DetailRow(label: 'No. WhatsApp / HP', value: e.phone),
                      Divider(height: 18, color: context.outlineCol),
                      _DetailRow(
                        label: 'Tanggal Daftar',
                        value: e.joinedAt != null ? Formatters.dateOnly(e.joinedAt!) : '-',
                      ),
                      Divider(height: 18, color: context.outlineCol),
                      _DetailRow(label: 'Transaksi Ditangani', value: '$txCount transaksi'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (isWait)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _confirmRejectAndDelete(context, e);
                          },
                          child: const Text('Tolak & Hapus'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            store.updateEmployeeStatus(e.id, AccountStatus.aktif);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Akun ${e.name} disetujui dan aktif!')),
                            );
                          },
                          child: const Text('Setujui Akun'),
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            store.resetEmployeePassword(e.id, 'warungku123');
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Password ${e.name} direset ke: warungku123')),
                            );
                          },
                          child: const Text('Reset Pass'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            store.updateEmployeeStatus(e.id, isAct ? AccountStatus.nonaktif : AccountStatus.aktif);
                            Navigator.pop(ctx);
                          },
                          child: Text(isAct ? 'Nonaktifkan' : 'Aktifkan'),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Tutup'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Manajemen Pegawai', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.textMain)),
                const SizedBox(height: 2),
                Text('Lihat detail akun, setujui kasir baru, atau hapus pendaftaran yang ditolak', style: TextStyle(fontSize: 12.5, color: context.textMuted)),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddEmployeeDialog(context),
              icon: const FigmaIcon(FigmaIcons.personAdd, size: 18),
              label: const Text('Tambah Kasir'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (store.employees.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.outlineCol),
            ),
            child: Center(
              child: Text('Belum ada akun pegawai terdaftar.', style: TextStyle(color: context.textMuted)),
            ),
          )
        else
          ...store.employees.map((e) {
            final isWait = e.status == AccountStatus.menunggu;
            final isAct = e.status == AccountStatus.aktif;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => _showEmployeeDetail(context, e),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isWait ? AppColors.amberBorder : context.outlineCol),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          UserAvatar(
                            name: e.name,
                            avatarBase64: e.avatarBase64,
                            radius: 21,
                            backgroundColor: context.primaryColor,
                            fontSize: 13,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(e.name, style: TextStyle(fontWeight: FontWeight.w700, color: context.textMain)),
                                Text('${e.username} · ${e.roleLabel} · ${e.phone}',
                                    style: TextStyle(fontSize: 12, color: context.textMuted)),
                              ],
                            ),
                          ),
                          StatusPill(
                            label: isWait ? 'Menunggu' : (isAct ? 'Aktif' : 'Nonaktif'),
                            bgColor: isWait ? AppColors.amberSoft : (isAct ? AppColors.greenSoft : AppColors.redSoft),
                            textColor: isWait ? AppColors.amberDark : (isAct ? AppColors.greenDark : AppColors.red),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _showEmployeeDetail(context, e),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            icon: const FigmaIcon(FigmaIcons.eye, size: 16),
                            label: const Text('Detail'),
                          ),
                          const SizedBox(width: 8),
                          if (isWait) ...[
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
                                onPressed: () => _confirmRejectAndDelete(context, e),
                                child: const Text('Tolak'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => store.updateEmployeeStatus(e.id, AccountStatus.aktif),
                                child: const Text('Setujui Akun'),
                              ),
                            ),
                          ] else ...[
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => store.updateEmployeeStatus(
                                  e.id,
                                  isAct ? AccountStatus.nonaktif : AccountStatus.aktif,
                                ),
                                child: Text(isAct ? 'Nonaktifkan Akses' : 'Aktifkan Kembali'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: context.textMuted),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.textMain),
          ),
        ),
      ],
    );
  }
}

class StoreInfoScreen extends StatefulWidget {
  const StoreInfoScreen({super.key});

  @override
  State<StoreInfoScreen> createState() => _StoreInfoScreenState();
}

class _StoreInfoScreenState extends State<StoreInfoScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _addrCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _nmidCtrl;
  late TextEditingController _footerCtrl;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final info = StoreScope.read(context).storeInfo;
    _nameCtrl = TextEditingController(text: info.name);
    _addrCtrl = TextEditingController(text: info.address);
    _phoneCtrl = TextEditingController(text: info.phone);
    _nmidCtrl = TextEditingController(text: info.qrisMerchantId);
    _footerCtrl = TextEditingController(text: info.receiptFooter);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addrCtrl.dispose();
    _phoneCtrl.dispose();
    _nmidCtrl.dispose();
    _footerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Info Warung', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.textMain)),
        const SizedBox(height: 4),
        Text('Identitas warung yang tampil di aplikasi kasir dan struk pembayaran',
            style: TextStyle(fontSize: 12.5, color: context.textMuted)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.outlineCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nama Warung')),
              const SizedBox(height: 12),
              TextField(controller: _addrCtrl, decoration: const InputDecoration(labelText: 'Alamat Warung')),
              const SizedBox(height: 12),
              TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'No. WhatsApp / Telepon')),
              const SizedBox(height: 12),
              TextField(controller: _nmidCtrl, decoration: const InputDecoration(labelText: 'Merchant ID QRIS (NMID)')),
              const SizedBox(height: 12),
              TextField(controller: _footerCtrl, decoration: const InputDecoration(labelText: 'Catatan Bawah Struk')),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  if (_nameCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nama warung wajib diisi')),
                    );
                    return;
                  }
                  store.updateStoreInfo(
                    store.storeInfo.copyWith(
                      name: _nameCtrl.text.trim(),
                      address: _addrCtrl.text.trim(),
                      phone: _phoneCtrl.text.trim(),
                      qrisMerchantId: _nmidCtrl.text.trim(),
                      receiptFooter: _footerCtrl.text.trim(),
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Info warung berhasil diperbarui!')),
                  );
                },
                child: const Text('Simpan Info Warung'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProfileScreen extends StatefulWidget {
  final VoidCallback onLogoutConfirmed;
  const ProfileScreen({super.key, required this.onLogoutConfirmed});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _userCtrl;
  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final store = StoreScope.read(context);
    _nameCtrl = TextEditingController(text: store.currentUserName);
    _userCtrl = TextEditingController(text: store.currentUsername);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _userCtrl.dispose();
    _oldPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      StoreScope.read(context).updateAvatarBase64(base64Encode(bytes));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto profil berhasil diperbarui!')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memilih foto profil pada perangkat ini')),
      );
    }
  }

  void _changePassword() {
    final oldP = _oldPassCtrl.text;
    final newP = _newPassCtrl.text;
    final confP = _confirmPassCtrl.text;

    if (oldP.isEmpty || newP.isEmpty || confP.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua kolom password wajib diisi')),
      );
      return;
    }
    if (newP.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password baru minimal 4 karakter')),
      );
      return;
    }
    if (newP != confP) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfirmasi password baru tidak cocok')),
      );
      return;
    }

    final ok = StoreScope.read(context).changePassword(oldPassword: oldP, newPassword: newP);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password lama tidak sesuai'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    _oldPassCtrl.clear();
    _newPassCtrl.clear();
    _confirmPassCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password berhasil diubah dan disimpan!'),
        backgroundColor: AppColors.greenDark,
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text('Anda akan keluar dari akun perangkat ini dan perlu masuk kembali untuk melanjutkan kasir.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );
    if (yes == true) widget.onLogoutConfirmed();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final hasAvatar = store.currentUserAvatarBase64 != null && store.currentUserAvatarBase64!.isNotEmpty;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Profil Pengguna', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.textMain)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.outlineCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      UserAvatar(
                        name: store.currentUserName,
                        avatarBase64: store.currentUserAvatarBase64,
                        radius: 30,
                        fontSize: 18,
                      ),
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: InkWell(
                          onTap: _pickAvatar,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: context.primaryColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: context.cardBg, width: 2),
                            ),
                            child: const Center(child: FigmaIcon(FigmaIcons.kamera, size: 13, color: Colors.white)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(store.currentUserName, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.textMain)),
                        Text(
                          store.isOwner ? 'Pemilik · ${store.storeInfo.name}' : 'Pegawai Kasir · ${store.storeInfo.name}',
                          style: TextStyle(fontSize: 12.5, color: context.textMuted),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: [
                            TextButton.icon(
                              onPressed: _pickAvatar,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              icon: const FigmaIcon(FigmaIcons.kamera, size: 15),
                              label: const Text('Ganti Foto Profil', style: TextStyle(fontSize: 12)),
                            ),
                            if (hasAvatar)
                              TextButton(
                                onPressed: () => store.updateAvatarBase64(null),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.red,
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text('Hapus Foto', style: TextStyle(fontSize: 12)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nama Lengkap')),
              const SizedBox(height: 12),
              TextField(controller: _userCtrl, decoration: const InputDecoration(labelText: 'Username')),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _confirmLogout,
                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
                      icon: const FigmaIcon(FigmaIcons.logout, size: 18),
                      label: const Text('Keluar'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_nameCtrl.text.trim().isEmpty || _userCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Nama dan username wajib diisi')),
                          );
                          return;
                        }
                        store.updateProfile(name: _nameCtrl.text, username: _userCtrl.text);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profil berhasil disimpan!')),
                        );
                      },
                      child: const Text('Simpan Profil'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Ganti Password card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.outlineCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  FigmaIcon(FigmaIcons.lockReset, color: context.primaryColor, size: 20),
                  const SizedBox(width: 8),
                  Text('Ganti Password', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.textMain)),
                  const Spacer(),
                  IconButton(
                    onPressed: () => setState(() => _obscurePass = !_obscurePass),
                    icon: FigmaIcon(_obscurePass ? FigmaIcons.eye : FigmaIcons.eyeOff, size: 19),
                    tooltip: _obscurePass ? 'Tampilkan password' : 'Sembunyikan password',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _oldPassCtrl,
                obscureText: _obscurePass,
                decoration: const InputDecoration(labelText: 'Password Lama'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _newPassCtrl,
                obscureText: _obscurePass,
                decoration: const InputDecoration(labelText: 'Password Baru (min. 4 karakter)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _confirmPassCtrl,
                obscureText: _obscurePass,
                decoration: const InputDecoration(labelText: 'Konfirmasi Password Baru'),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: _changePassword,
                icon: const FigmaIcon(FigmaIcons.key, size: 18),
                label: const Text('Perbarui Password'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class MobileMoreMenuScreen extends StatelessWidget {
  final ValueChanged<String> onSelectRoute;
  final VoidCallback onLogout;
  const MobileMoreMenuScreen({super.key, required this.onSelectRoute, required this.onLogout});

  Future<void> _confirmLogout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text('Anda akan keluar dari akun perangkat ini dan perlu masuk kembali untuk melanjutkan kasir.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );
    if (yes == true) onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Menu Lainnya', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.textMain)),
        Text('Operasional & pengaturan ${store.storeInfo.name}', style: TextStyle(fontSize: 12.5, color: context.textMuted)),
        const SizedBox(height: 14),
        _MenuTile(
          icon: FigmaIcons.kategori,
          title: 'Kategori Barang',
          subtitle: '${store.categories.length} kategori produk',
          onTap: () => onSelectRoute('kategori'),
        ),
        if (store.isOwner) ...[
          _MenuTile(
            icon: FigmaIcons.laporan,
            title: 'Laporan Penjualan & Laba',
            subtitle: 'Rekap omzet, HPP, dan stok',
            onTap: () => onSelectRoute('laporan'),
          ),
          _MenuTile(
            icon: FigmaIcons.pegawai,
            title: 'Manajemen Pegawai',
            subtitle: '${store.employees.length} akun terdaftar',
            onTap: () => onSelectRoute('pegawai'),
          ),
          _MenuTile(
            icon: FigmaIcons.warung,
            title: 'Info Warung',
            subtitle: store.storeInfo.name,
            onTap: () => onSelectRoute('info'),
          ),
        ],
        _MenuTile(
          icon: FigmaIcons.palette,
          title: 'Tema & Warna',
          subtitle: store.isDark ? 'Mode Gelap aktif' : 'Mode Terang aktif',
          onTap: () => onSelectRoute('tema'),
        ),
        _MenuTile(
          icon: FigmaIcons.person,
          title: 'Profil Pengguna',
          subtitle: '${store.currentUserName} (@${store.currentUsername})',
          onTap: () => onSelectRoute('profil'),
        ),
        const SizedBox(height: 6),
        _MenuTile(
          icon: FigmaIcons.logout,
          title: 'Keluar dari Akun',
          subtitle: 'Ganti akun Pemilik atau Kasir',
          isDanger: true,
          onTap: () => _confirmLogout(context),
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  final FigmaIconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDanger;
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isDanger ? AppColors.red : context.primaryColor;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: context.outlineCol),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Center(child: FigmaIcon(icon, color: accent)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: isDanger ? AppColors.red : context.textMain)),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: context.textMuted)),
                  ],
                ),
              ),
              FigmaIcon(FigmaIcons.chevronRight, size: 18, color: context.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
