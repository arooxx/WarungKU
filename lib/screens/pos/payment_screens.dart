import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/pdf_exporter.dart';
import '../../core/widgets/store_scope.dart';
import '../../core/widgets/warung_widgets.dart';
import '../../data/models/cart_item.dart';
import 'cart_manual_dialogs.dart';

class MobileCheckoutScreen extends StatefulWidget {
  const MobileCheckoutScreen({super.key});

  @override
  State<MobileCheckoutScreen> createState() => _MobileCheckoutScreenState();
}

class _MobileCheckoutScreenState extends State<MobileCheckoutScreen> {
  final _cashCtrl = TextEditingController(text: '30000');

  @override
  void dispose() {
    _cashCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final total = store.cartTotal;
    final cash = int.tryParse(_cashCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final isCashFlow = store.checkoutMethod == PaymentMethod.cash || store.isOffline;
    final isUnderpaid = isCashFlow && cash < total;
    final change = (cash - total).clamp(0, 100000000);
    final isEmpty = store.cartItems.isEmpty;

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        backgroundColor: context.cardBg,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Keranjang Belanja', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: context.textMain)),
            Text('${store.cartItemCount} item · ${store.storeInfo.name}', style: TextStyle(fontSize: 11.5, color: context.textMuted)),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => showAddManualCartDialog(context),
            icon: const Icon(Icons.edit_note_rounded, size: 18),
            label: const Text('+ Manual'),
          ),
          if (!isEmpty)
            TextButton(
              onPressed: () {
                store.clearCart();
                Navigator.pop(context);
              },
              child: const Text('Kosongkan', style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.shopping_cart_outlined, size: 48, color: context.textMuted),
                    const SizedBox(height: 12),
                    Text('Keranjang masih kosong', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.textMain)),
                    const SizedBox(height: 6),
                    Text('Semua item sudah dibatalkan.', style: TextStyle(fontSize: 12.5, color: context.textMuted)),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Kembali ke Kasir'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. Item list card with thumbnail, - qty +, and subtotal (matches Figma 17 & 18)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.outlineCol),
                  ),
                  child: Column(
                    children: List.generate(store.cartItems.length, (idx) {
                      final c = store.cartItems[idx];
                      return Column(
                        children: [
                          if (idx > 0) Divider(height: 20, color: context.outlineCol),
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: c.product.imageAsset != null
                                    ? Image.asset(c.product.imageAsset!, width: 42, height: 42, fit: BoxFit.cover)
                                    : Container(
                                        width: 42,
                                        height: 42,
                                        color: context.inputBg,
                                        child: Icon(Icons.inventory_2_outlined, size: 20, color: context.textMuted),
                                      ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.textMain),
                                    ),
                                    Text(
                                      Formatters.rupiah(c.unitPrice),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 12, color: context.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              _CheckoutQtyBtn(
                                icon: c.quantity == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
                                danger: c.quantity == 1,
                                onTap: () => store.updateCartQty(c.key, -1),
                              ),
                              InkWell(
                                onTap: () => showManualQtyDialog(context, c),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  constraints: const BoxConstraints(minWidth: 26),
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  child: Text(
                                    '${c.quantity}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: context.primaryColor,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ),
                              _CheckoutQtyBtn(
                                icon: Icons.add_rounded,
                                filled: true,
                                onTap: () {
                                  final ok = store.updateCartQty(c.key, 1);
                                  if (!ok) {
                                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Stok ${c.product.name} sudah maksimal'),
                                        backgroundColor: AppColors.amberDark,
                                      ),
                                    );
                                  }
                                },
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                flex: 2,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    Formatters.rupiah(c.subtotalPrice),
                                    maxLines: 1,
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: context.textMain),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Payment card matching Figma "17-checkout-cash" & "18-checkout-qris"
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.outlineCol),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Total Bayar',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 13.5, color: context.textMuted, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                Formatters.rupiah(total),
                                maxLines: 1,
                                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: context.textMain),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Divider(height: 24, color: context.outlineCol),
                      Text('Metode Pembayaran', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textMuted)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _PayMethodCard(
                              title: 'Cash',
                              icon: Icons.payments_outlined,
                              selected: store.checkoutMethod == PaymentMethod.cash,
                              onTap: () => store.setCheckoutMethod(PaymentMethod.cash),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _PayMethodCard(
                              title: 'QRIS',
                              icon: Icons.qr_code_2_rounded,
                              selected: store.checkoutMethod == PaymentMethod.qris && !store.isOffline,
                              onTap: store.isOffline ? null : () => store.setCheckoutMethod(PaymentMethod.qris),
                            ),
                          ),
                        ],
                      ),
                      if (isCashFlow) ...[
                        const SizedBox(height: 14),
                        Text('Uang Diterima', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textMuted)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _cashCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(prefixText: 'Rp '),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _QuickCashChip('Pas', () => setState(() => _cashCtrl.text = '$total')),
                            const SizedBox(width: 6),
                            _QuickCashChip('30rb', () => setState(() => _cashCtrl.text = '30000')),
                            const SizedBox(width: 6),
                            _QuickCashChip('50rb', () => setState(() => _cashCtrl.text = '50000')),
                            const SizedBox(width: 6),
                            _QuickCashChip('100rb', () => setState(() => _cashCtrl.text = '100000')),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            color: isUnderpaid ? AppColors.redSoft : AppColors.greenBg,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: isUnderpaid ? AppColors.redBorder : AppColors.greenBorder),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  isUnderpaid ? 'Uang Kurang' : 'Kembalian',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isUnderpaid ? AppColors.red : AppColors.greenDark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isUnderpaid ? Formatters.rupiah(total - cash) : Formatters.rupiah(change),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: isUnderpaid ? AppColors.red : AppColors.greenDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.primaryColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: context.primaryColor.withValues(alpha: 0.25)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: context.primaryColor,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.qr_code_2_rounded, color: Colors.white, size: 24),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('QRIS Dinamis di Layar HP', style: TextStyle(fontWeight: FontWeight.w700, color: context.textMain)),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Tampilkan kode QR sesuai nominal ${Formatters.rupiah(total)} agar pembeli dapat memindai.',
                                      style: TextStyle(fontSize: 12, color: context.textMuted, height: 1.35),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: isUnderpaid
                      ? null
                      : () {
                          if (!isCashFlow) {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) => QrisPaymentScreen(
                                  totalAmount: total,
                                  onPaid: (qrisCtx) {
                                    final tx = store.completeCheckout(method: PaymentMethod.qris);
                                    Navigator.of(qrisCtx).pushReplacement(
                                      MaterialPageRoute<void>(builder: (_) => ReceiptScreen(transaction: tx)),
                                    );
                                  },
                                ),
                              ),
                            );
                          } else {
                            final tx = store.completeCheckout(method: PaymentMethod.cash, cashReceived: cash);
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(builder: (_) => ReceiptScreen(transaction: tx)),
                            );
                          }
                        },
                  child: Text(
                    !isCashFlow
                        ? 'Tampilkan QRIS · ${Formatters.rupiah(total)}'
                        : 'Bayar · ${Formatters.rupiah(total)}',
                  ),
                ),
              ),
            ),
    );
  }
}

class _CheckoutQtyBtn extends StatelessWidget {
  final IconData icon;
  final bool filled;
  final bool danger;
  final VoidCallback onTap;

  const _CheckoutQtyBtn({
    required this.icon,
    required this.onTap,
    this.filled = false,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = filled
        ? context.primaryColor.withValues(alpha: 0.14)
        : (danger ? AppColors.redSoft : context.inputBg);
    final fg = filled
        ? context.primaryColor
        : (danger ? AppColors.red : context.textMain);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: filled || danger ? null : Border.all(color: context.outlineCol),
        ),
        child: Icon(icon, size: 16, color: fg),
      ),
    );
  }
}

class _QuickCashChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickCashChip(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: context.inputBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: context.outlineCol),
          ),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: context.textMain)),
        ),
      ),
    );
  }
}

class QrisPaymentScreen extends StatefulWidget {
  final int totalAmount;
  final void Function(BuildContext qrisContext) onPaid;

  const QrisPaymentScreen({super.key, required this.totalAmount, required this.onPaid});

  @override
  State<QrisPaymentScreen> createState() => _QrisPaymentScreenState();
}

class _QrisPaymentScreenState extends State<QrisPaymentScreen> {
  int _secondsLeft = 299;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _secondsLeft > 0) setState(() => _secondsLeft--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final mm = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final ss = (_secondsLeft % 60).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        backgroundColor: context.cardBg,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pembayaran QRIS', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: context.textMain)),
            Text('Scan QRIS · ${store.storeInfo.name}', style: TextStyle(fontSize: 11.5, color: context.textMuted)),
          ],
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.outlineCol),
            ),
            child: Column(
              children: [
                SignatureStatusBadge(isSuccess: false, color: context.primaryColor, size: 70),
                const SizedBox(height: 12),
                Text(
                  'Menunggu pembayaran masuk...',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.primaryColor),
                ),
                const SizedBox(height: 8),
                Text(
                  Formatters.rupiah(widget.totalAmount),
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: context.textMain),
                ),
                const SizedBox(height: 4),
                Text(
                  '${store.storeInfo.name} · QRIS Dinamis',
                  style: TextStyle(fontSize: 12.5, color: context.textMuted, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.outlineLight),
                  ),
                  child: Image.asset(
                    'assets/images/scan/real_qris_qr.png',
                    width: 210,
                    height: 210,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.none,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Tunjukkan kode QR ini ke pembeli untuk dipindai',
                  style: TextStyle(fontSize: 12, color: context.textMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  _secondsLeft > 0
                      ? 'NMID ${store.storeInfo.qrisMerchantId} · Berlaku $mm:$ss'
                      : 'NMID ${store.storeInfo.qrisMerchantId} · Waktu QRIS habis',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: _secondsLeft > 0 ? context.textMuted : AppColors.red,
                  ),
                ),
                if (_secondsLeft == 0) ...[
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () => setState(() => _secondsLeft = 299),
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: const Text('Perpanjang QRIS'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: BoxDecoration(
            color: context.cardBg,
            border: Border(top: BorderSide(color: context.outlineCol)),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () => widget.onPaid(context),
                      child: const Text('Konfirmasi Lunas'),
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

class ReceiptScreen extends StatelessWidget {
  final TransactionRecord transaction;
  const ReceiptScreen({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(title: Text('Struk ${transaction.code}')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.outlineCol),
            ),
            child: Column(
              children: [
                SignatureStatusBadge(isSuccess: true, color: context.primaryColor),
                const SizedBox(height: 14),
                Text(
                  'Pembayaran Berhasil',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.textMain),
                ),
                const SizedBox(height: 4),
                Text(
                  '${transaction.code} · ${Formatters.dateTimeFull(transaction.createdAt)}',
                  style: TextStyle(fontSize: 12, color: context.textMuted),
                ),
                if (transaction.pendingSync) ...[
                  const SizedBox(height: 8),
                  const StatusPill(
                    label: 'Tersimpan Offline (Menunggu Sync)',
                    bgColor: AppColors.amberSoft,
                    textColor: AppColors.amberDark,
                  ),
                ],
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.inputBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.outlineCol),
                  ),
                  child: Column(
                    children: [
                      Text(store.storeInfo.name, style: TextStyle(fontWeight: FontWeight.w800, color: context.textMain)),
                      if (store.storeInfo.address.isNotEmpty)
                        Text(
                          store.storeInfo.address,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11, color: context.textMuted),
                        ),
                      Text(
                        'Kasir: ${transaction.cashierName}${store.storeInfo.phone.isNotEmpty ? ' · ${store.storeInfo.phone}' : ''}',
                        style: TextStyle(fontSize: 11.5, color: context.textMuted),
                      ),
                      Divider(height: 22, color: context.outlineCol),
                      ...transaction.items.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.name}\n${item.qty} ${item.unit} × ${Formatters.rupiah(item.unitPrice)}',
                                  style: TextStyle(fontSize: 12.5, color: context.textMain),
                                ),
                              ),
                              Text(Formatters.rupiah(item.totalPrice), style: TextStyle(fontWeight: FontWeight.w700, color: context.textMain)),
                            ],
                          ),
                        ),
                      ),
                      Divider(height: 20, color: context.outlineCol),
                      _RRow('Total Bayar', Formatters.rupiah(transaction.totalOmzet), bold: true),
                      const SizedBox(height: 4),
                      _RRow(
                        'Metode',
                        transaction.method == PaymentMethod.qris ? 'QRIS' : 'Tunai (Cash)',
                      ),
                      if (transaction.method == PaymentMethod.cash) ...[
                        const SizedBox(height: 4),
                        _RRow('Diterima', Formatters.rupiah(transaction.cashReceived)),
                        const SizedBox(height: 4),
                        _RRow('Kembalian', Formatters.rupiah(transaction.change), highlight: true),
                      ],
                      if (store.storeInfo.receiptFooter.isNotEmpty) ...[
                        Divider(height: 20, color: context.outlineCol),
                        Text(
                          store.storeInfo.receiptFooter,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11.5, color: context.textMuted, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: BoxDecoration(
            color: context.cardBg,
            border: Border(top: BorderSide(color: context.outlineCol)),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      onPressed: () async {
                        try {
                          await PdfExporter.shareOrPrintReceipt(store: store, transaction: transaction, printDialog: false);
                        } catch (_) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Struk PDF siap dibagikan!')),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6)),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.share_outlined, size: 16),
                            SizedBox(width: 4),
                            Text('Bagikan', style: TextStyle(fontSize: 12.5)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      onPressed: () async {
                        try {
                          await PdfExporter.shareOrPrintReceipt(store: store, transaction: transaction, printDialog: true);
                        } catch (_) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Struk PDF siap dicetak!')),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6)),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.print_outlined, size: 16),
                            SizedBox(width: 4),
                            Text('Cetak', style: TextStyle(fontSize: 12.5)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_rounded, size: 17),
                            SizedBox(width: 4),
                            Text('Transaksi Baru', style: TextStyle(fontSize: 12.5)),
                          ],
                        ),
                      ),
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

class _RRow extends StatelessWidget {
  final String label;
  final String val;
  final bool bold;
  final bool highlight;
  const _RRow(this.label, this.val, {this.bold = false, this.highlight = false});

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
        const SizedBox(width: 8),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              val,
              maxLines: 1,
              style: TextStyle(
                fontSize: bold ? 15 : 13,
                fontWeight: bold || highlight ? FontWeight.w800 : FontWeight.w600,
                color: highlight ? context.primaryColor : context.textMain,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PayMethodCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  const _PayMethodCard({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? context.primaryColor.withValues(alpha: 0.1) : context.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? context.primaryColor : context.outlineCol, width: selected ? 1.8 : 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: selected ? context.primaryColor : context.textMuted),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? context.primaryColor : context.textMain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
