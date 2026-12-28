import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/user_employee.dart';
import '../../core/widgets/store_scope.dart';
import '../../core/widgets/warung_widgets.dart';

class OwnerSuccessScreen extends StatelessWidget {
  final VoidCallback onStartCashier;
  final VoidCallback onOpenDashboard;

  const OwnerSuccessScreen({
    super.key,
    required this.onStartCashier,
    required this.onOpenDashboard,
  });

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
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: context.outlineCol),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SignatureStatusBadge(isSuccess: true, color: context.primaryColor),
                    const SizedBox(height: 18),
                    Text(
                      'Akun Pemilik Berhasil Dibuat',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: context.textMain),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${store.storeInfo.name} Anda sudah aktif penuh dan siap digunakan untuk mencatat penjualan serta stok.',
                      style: TextStyle(fontSize: 13, color: context.textMuted, height: 1.45),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.inputBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: context.outlineCol),
                      ),
                      child: Column(
                        children: [
                          _SummaryRow(label: 'Nama Warung', value: store.storeInfo.name),
                          Divider(height: 22, color: context.outlineCol),
                          _SummaryRow(label: 'Akun Pemilik', value: '${store.currentUserName} (@${store.currentUsername})'),
                          Divider(height: 22, color: context.outlineCol),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Status Akun', style: TextStyle(fontSize: 12.5, color: context.textMuted)),
                              const StatusPill(
                                label: 'Aktif Penuh',
                                bgColor: AppColors.greenSoft,
                                textColor: AppColors.greenDark,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onStartCashier,
                        child: const Text('Mulai Pakai Kasir →'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: onOpenDashboard,
                      child: Text(
                        'Buka Dashboard Pemilik',
                        style: TextStyle(fontWeight: FontWeight.w600, color: context.primaryColor),
                      ),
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

class PendingApprovalScreen extends StatelessWidget {
  final VoidCallback onBackLogin;
  const PendingApprovalScreen({super.key, required this.onBackLogin});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final pending = store.employees.where((e) => e.status == AccountStatus.menunggu).firstOrNull ??
        (store.employees.isNotEmpty ? store.employees.first : null);
    return Scaffold(
      backgroundColor: context.pageBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: context.outlineCol),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SignatureStatusBadge(isSuccess: false, color: AppColors.amber),
                    const SizedBox(height: 18),
                    Text(
                      'Menunggu Persetujuan',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: context.textMain),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Permintaan akun kasir Anda sudah dikirim dan sedang menunggu persetujuan pemilik ${store.storeInfo.name}.',
                      style: TextStyle(fontSize: 13, color: context.textMuted, height: 1.45),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.inputBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: context.outlineCol),
                      ),
                      child: Column(
                        children: [
                          _SummaryRow(label: 'Nama Lengkap', value: pending?.name ?? 'Rizky Pratama'),
                          Divider(height: 22, color: context.outlineCol),
                          _SummaryRow(label: 'Username', value: pending?.username ?? '@rizky_kasir'),
                          Divider(height: 22, color: context.outlineCol),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Status Akun', style: TextStyle(fontSize: 12.5, color: context.textMuted)),
                              const StatusPill(
                                label: 'Menunggu Pemilik',
                                bgColor: AppColors.amberSoft,
                                textColor: AppColors.amberDark,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onBackLogin,
                        child: const Text('Kembali ke Login'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Anda dapat masuk setelah pemilik menyetujui akun di menu Pegawai.',
                      style: TextStyle(fontSize: 11.5, color: context.textMuted),
                      textAlign: TextAlign.center,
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

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12.5, color: context.textMuted)),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textMain)),
      ],
    );
  }
}
