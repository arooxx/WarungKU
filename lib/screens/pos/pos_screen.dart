import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/figma_icon.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/store_scope.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/cart_item.dart';
import '../../data/models/product.dart';
import '../../data/state/warung_store.dart';
import 'cart_manual_dialogs.dart';
import 'payment_screens.dart';
import 'scan_screen.dart';

class PosScreen extends StatefulWidget {
  final VoidCallback onAddProductRequested;
  final VoidCallback? onOpenDashboard;
  final VoidCallback? onOpenProfile;

  const PosScreen({
    super.key,
    required this.onAddProductRequested,
    this.onOpenDashboard,
    this.onOpenProfile,
  });

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _searchCtrl = TextEditingController();
  final _cashCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    _cashCtrl.dispose();
    super.dispose();
  }

  void _onTapProduct(Product p) {
    final store = StoreScope.read(context);
    if (p.isOutOfStock) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Stok ${p.name} sedang habis'),
          backgroundColor: AppColors.red,
          duration: const Duration(milliseconds: 1200),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (p.allowRetail) {
      _showUnitPicker(p);
    } else {
      final added = store.addToCart(p);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added ? '${p.name} ditambahkan ke keranjang' : 'Stok ${p.name} di keranjang sudah maksimal',
          ),
          backgroundColor: added ? null : AppColors.amberDark,
          duration: const Duration(milliseconds: 1000),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _showUnitPicker(Product product) async {
    final store = StoreScope.read(context);
    bool isRetail = true;
    int qty = 1;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final maxQty = store.availableToAdd(product, isRetail: isRetail);
          if (maxQty > 0 && qty > maxQty) {
            qty = maxQty;
          }
          final unitPrice = isRetail ? product.retailPrice : product.sellPrice;
          final subtotal = unitPrice * qty;
          return Dialog(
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pilih Satuan Penjualan',
                                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: context.textMain),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Produk mendukung jual grosir maupun eceran',
                                style: TextStyle(fontSize: 12, color: context.textMuted),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const FigmaIcon(FigmaIcons.close, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.inputBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: context.outlineCol),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(product.name, style: TextStyle(fontWeight: FontWeight.w700, color: context.textMain)),
                                const SizedBox(height: 2),
                                Text(
                                  'Stok tersedia: ${product.stockSummary} (isi ${product.retailPerPack} ${product.retailUnit.toLowerCase()})',
                                  style: TextStyle(fontSize: 11.5, color: context.textMuted),
                                ),
                              ],
                            ),
                          ),
                          const StatusPill(
                            label: 'Bisa Satuan',
                            bgColor: AppColors.amberSoft,
                            textColor: AppColors.amberDark,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _UnitOptionCard(
                      title: 'Satuan / Ecer (${product.retailUnit})',
                      subtitle: 'Sisa dapat ditambah: ${store.availableToAdd(product, isRetail: true)} ${product.retailUnit.toLowerCase()}',
                      price: Formatters.rupiah(product.retailPrice),
                      selected: isRetail,
                      onTap: () => setModalState(() {
                        isRetail = true;
                        final nextMax = store.availableToAdd(product, isRetail: true);
                        qty = nextMax > 0 ? qty.clamp(1, nextMax) : 1;
                      }),
                    ),
                    const SizedBox(height: 10),
                    _UnitOptionCard(
                      title: '1 ${product.unit} (${product.retailPerPack} ${product.retailUnit})',
                      subtitle:
                          'Hemat ${Formatters.rupiah((product.retailPrice * product.retailPerPack) - product.sellPrice)} · Sisa ${store.availableToAdd(product, isRetail: false)} ${product.unit.toLowerCase()}',
                      price: Formatters.rupiah(product.sellPrice),
                      selected: !isRetail,
                      onTap: () => setModalState(() {
                        isRetail = false;
                        final nextMax = store.availableToAdd(product, isRetail: false);
                        qty = nextMax > 0 ? qty.clamp(1, nextMax) : 1;
                      }),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text(
                          'Jumlah (${isRetail ? product.retailUnit : product.unit})',
                          style: TextStyle(fontWeight: FontWeight.w600, color: context.textMain),
                        ),
                        const Spacer(),
                        _StepButton(
                          icon: FigmaIcons.remove,
                          filled: false,
                          onTap: () => setModalState(() => qty = qty > 1 ? qty - 1 : 1),
                        ),
                        SizedBox(
                          width: 38,
                          child: Text(
                            '$qty',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textMain),
                          ),
                        ),
                        _StepButton(
                          icon: FigmaIcons.add,
                          filled: true,
                          onTap: () => setModalState(() {
                            if (qty < maxQty) qty++;
                          }),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          Formatters.rupiah(subtotal),
                          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: context.textMain),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Batal'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 4,
                          child: ElevatedButton(
                            onPressed: maxQty <= 0
                                ? null
                                : () {
                                    store.addToCart(product, isRetail: isRetail, qty: qty);
                                    Navigator.pop(ctx);
                                  },
                            child: Text(
                              maxQty <= 0 ? 'Stok Terbatas' : 'Tambah · ${Formatters.rupiah(subtotal)}',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openScan() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ScanScreen()),
    );
  }

  void _processDesktopPayment(WarungStore store) {
    if (store.cartItems.isEmpty) return;
    if (store.checkoutMethod == PaymentMethod.qris && !store.isOffline) {
      final total = store.cartTotal;
      Navigator.of(context).push(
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
      return;
    }

    final received = int.tryParse(_cashCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    if (received < store.cartTotal) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Uang diterima kurang ${Formatters.rupiah(store.cartTotal - received)}'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }
    final tx = store.completeCheckout(method: PaymentMethod.cash, cashReceived: received);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ReceiptScreen(transaction: tx)),
    );
  }

  void _openMobileCheckout(WarungStore store) {
    if (store.cartItems.isEmpty) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const MobileCheckoutScreen()),
    );
  }

  FigmaIconData _categoryIcon(String cat) {
    switch (cat.toLowerCase()) {
      case 'semua':
        return FigmaIcons.menu;
      case 'minuman':
        return FigmaIcons.drink;
      case 'makanan':
        return FigmaIcons.food;
      case 'sembako':
        return FigmaIcons.shoppingBag;
      case 'obat':
        return FigmaIcons.medical;
      case 'rokok':
        return FigmaIcons.barang;
      default:
        return FigmaIcons.kategori;
    }
  }

  Widget _buildOfflineToggle(WarungStore store) {
    return InkWell(
      onTap: () {
        if (store.pendingSyncCount > 0) {
          store.syncOfflineTransactions();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Transaksi offline berhasil disinkronkan!')),
          );
        } else {
          store.toggleOffline();
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: store.isOffline ? AppColors.amberSoft : AppColors.greenSoft,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: store.isOffline ? AppColors.amberBorder : AppColors.greenBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FigmaIcon(
              store.isOffline ? FigmaIcons.offline : FigmaIcons.cloudDone,
              size: 15,
              color: store.isOffline ? AppColors.amberDark : AppColors.greenDark,
            ),
            const SizedBox(width: 5),
            Text(
              store.isOffline ? 'Offline' : 'Online',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: store.isOffline ? AppColors.amberDark : AppColors.greenDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineBanner(WarungStore store) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.amberSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.amberBorder),
      ),
      child: Row(
        children: [
          const FigmaIcon(FigmaIcons.offline, size: 18, color: AppColors.amberDark),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              store.pendingSyncCount > 0
                  ? 'Mode Offline Aktif · ${store.pendingSyncCount} antrean (${Formatters.rupiah(store.pendingSyncTotal)}) tersimpan aman di perangkat'
                  : 'Sedang Offline · Transaksi tunai tetap berjalan & otomatis tersinkron saat sinyal kembali.',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.amberDark),
            ),
          ),
          if (store.pendingSyncCount > 0)
            TextButton(
              onPressed: store.syncOfflineTransactions,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.amberDark,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: Size.zero,
              ),
              child: const Text('Sinkronkan', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 720;
    final filtered = store.filteredProducts;
    final cats = ['Semua', ...store.categories];

    return Column(
      children: [
        // Integrated Desktop Topbar matching Figma Desktop UI, or Mobile Search Strip
        if (isWide)
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: context.cardBg,
              border: Border(bottom: BorderSide(color: context.outlineCol)),
            ),
            child: Row(
              children: [
                const WarungBrandMark(iconSize: 32),
                const SizedBox(width: 10),
                if (width >= 960) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: context.inputBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: context.outlineCol),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FigmaIcon(FigmaIcons.warung, size: 15, color: context.primaryColor),
                        const SizedBox(width: 5),
                        Text(store.storeInfo.name, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: context.textMain)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 40,
                              child: TextField(
                                controller: _searchCtrl,
                                onChanged: store.setSearchQuery,
                                decoration: InputDecoration(
                                  hintText: 'Cari nama barang atau scan barcode...',
                                  prefixIcon: const Center(widthFactor: 1, child: FigmaIcon(FigmaIcons.search, size: 18)),
                                  suffixIcon: store.searchQuery.isNotEmpty
                                      ? IconButton(
                                          onPressed: () {
                                            _searchCtrl.clear();
                                            store.setSearchQuery('');
                                          },
                                          icon: const FigmaIcon(FigmaIcons.close, size: 17),
                                        )
                                      : null,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(22),
                                    borderSide: BorderSide(color: context.outlineCol),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(22),
                                    borderSide: BorderSide(color: context.outlineCol),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(22),
                                    borderSide: BorderSide(color: context.primaryColor, width: 1.5),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 40,
                            width: 40,
                            child: Tooltip(
                              message: 'Scan Barcode Tambah Stok',
                              child: ElevatedButton(
                                onPressed: _openScan,
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(40, 40),
                                  shape: const CircleBorder(),
                                ),
                                child: const Center(child: FigmaIcon(FigmaIcons.scan, size: 19, color: Colors.white)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _buildOfflineToggle(store),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: widget.onOpenDashboard,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: const FigmaIcon(FigmaIcons.dashboard, size: 17),
                  label: const Text('Dashboard', style: TextStyle(fontSize: 13)),
                ),
                if (width >= 900) ...[
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: widget.onOpenProfile,
                    borderRadius: BorderRadius.circular(20),
                    child: Row(
                      children: [
                        UserAvatar(
                          name: store.currentUserName,
                          avatarBase64: store.currentUserAvatarBase64,
                          radius: 16,
                          fontSize: 12,
                        ),
                        const SizedBox(width: 7),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(store.currentUserName, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: context.textMain)),
                            Text(store.isOwner ? 'Pemilik' : 'Kasir', style: TextStyle(fontSize: 10.5, color: context.textMuted)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: BoxDecoration(
              color: context.cardBg,
              border: Border(bottom: BorderSide(color: context.outlineCol)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: store.setSearchQuery,
                        decoration: InputDecoration(
                          hintText: 'Cari nama barang atau scan barcode...',
                          prefixIcon: const Center(widthFactor: 1, child: FigmaIcon(FigmaIcons.search, size: 19)),
                          suffixIcon: store.searchQuery.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    store.setSearchQuery('');
                                  },
                                  icon: const FigmaIcon(FigmaIcons.close, size: 18),
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 44,
                      width: 46,
                      child: ElevatedButton(
                        onPressed: _openScan,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Center(child: FigmaIcon(FigmaIcons.scan, size: 21, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                if (store.isOffline || store.pendingSyncCount > 0) ...[
                  const SizedBox(height: 10),
                  _buildOfflineBanner(store),
                ],
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: cats.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final cat = cats[idx];
                      final selected = store.selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => store.setCategory(cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: selected ? context.primaryColor : context.inputBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: selected ? context.primaryColor : context.outlineCol),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                              color: selected ? Colors.white : context.textMain,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

        // Main Content: Split view on Desktop, Grid + Floating Cart Bar on Mobile
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    if (isWide && (store.isOffline || store.pendingSyncCount > 0))
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                        child: _buildOfflineBanner(store),
                      ),
                    // Figma Desktop Category Icon Cards Row (supports >6 categories cleanly)
                    if (isWide)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
                        child: cats.length <= 6
                            ? Row(
                                children: cats.map((cat) {
                                  final selected = store.selectedCategory == cat;
                                  return Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: _DesktopCategoryCard(
                                        label: cat,
                                        icon: _categoryIcon(cat),
                                        selected: selected,
                                        onTap: () => store.setCategory(cat),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              )
                            : SizedBox(
                                height: 68,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: cats.length,
                                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                                  itemBuilder: (_, idx) {
                                    final cat = cats[idx];
                                    return SizedBox(
                                      width: 112,
                                      child: _DesktopCategoryCard(
                                        label: cat,
                                        icon: _categoryIcon(cat),
                                        selected: store.selectedCategory == cat,
                                        onTap: () => store.setCategory(cat),
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ),
                    Expanded(
                      child: filtered.isEmpty
                          ? _EmptySearchCard(
                              query: store.searchQuery,
                              storeName: store.storeInfo.name,
                              onReset: () {
                                _searchCtrl.clear();
                                store.setSearchQuery('');
                                store.setCategory('Semua');
                              },
                              onAddNew: widget.onAddProductRequested,
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final w = constraints.maxWidth;
                                final cols = !isWide ? 2 : (w >= 860 ? 4 : (w >= 540 ? 3 : 2));
                                return GridView.builder(
                                  padding: EdgeInsets.fromLTRB(isWide ? 18 : 14, 12, isWide ? 18 : 14, isWide ? 18 : 88),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: cols,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: isWide ? 0.92 : 0.78,
                                  ),
                                  itemCount: filtered.length,
                                  itemBuilder: (_, idx) {
                                    final p = filtered[idx];
                                    final cartQty = store.cartItems
                                        .where((c) => c.product.id == p.id)
                                        .fold(0, (s, c) => s + c.quantity);
                                    return _ProductCard(
                                      product: p,
                                      cartQty: cartQty,
                                      onTap: () => _onTapProduct(p),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
              if (isWide)
                Container(
                  width: width >= 1100 ? 360 : 320,
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    border: Border(left: BorderSide(color: context.outlineCol)),
                  ),
                  child: _DesktopCartPanel(
                    cashCtrl: _cashCtrl,
                    onPay: () => _processDesktopPayment(store),
                  ),
                ),
            ],
          ),
        ),

        // Mobile floating cart bar
        if (!isWide)
          Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            decoration: BoxDecoration(
              color: context.pageBg,
              border: Border(top: BorderSide(color: context.outlineCol)),
            ),
            child: InkWell(
              onTap: store.cartItems.isEmpty ? null : () => _openMobileCheckout(store),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: store.cartItems.isEmpty ? context.cardBg : AppColors.navy,
                  borderRadius: BorderRadius.circular(16),
                  border: store.cartItems.isEmpty ? Border.all(color: context.outlineCol) : null,
                ),
                child: store.cartItems.isEmpty
                    ? Row(
                        children: [
                          FigmaIcon(FigmaIcons.shoppingCart, size: 20, color: context.textMuted),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Keranjang kosong · Ketuk produk',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 13, color: context.textMuted),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('Rp 0', style: TextStyle(fontWeight: FontWeight.w700, color: context.textMuted)),
                        ],
                      )
                    : Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(color: context.primaryColor, shape: BoxShape.circle),
                            alignment: Alignment.center,
                            child: Text(
                              '${store.cartItemCount}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${store.cartItemCount} item di keranjang',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                                ),
                                Text(
                                  Formatters.rupiah(store.cartTotal),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            decoration: BoxDecoration(
                              color: context.primaryColor,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Text(
                              'Bayar →',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final int cartQty;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.cartQty, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: cartQty > 0 ? context.primaryColor : context.outlineCol,
            width: cartQty > 0 ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: context.inputBg,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ProductImageBox(
                      product: product,
                      fit: BoxFit.cover,
                      borderRadius: BorderRadius.circular(11),
                      iconSize: 34,
                    ),
                  ),
                  if (cartQty > 0)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: context.primaryColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$cartQty',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  if (product.isOutOfStock)
                    const Positioned(
                      top: 6,
                      right: 6,
                      child: StatusPill(
                        label: 'Habis',
                        bgColor: AppColors.redSoft,
                        textColor: AppColors.red,
                      ),
                    )
                  else if (product.allowRetail)
                    const Positioned(
                      top: 6,
                      right: 6,
                      child: StatusPill(
                        label: 'Bisa Satuan',
                        bgColor: AppColors.amberSoft,
                        textColor: AppColors.amberDark,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.textMain),
            ),
            const SizedBox(height: 2),
            Text(
              product.allowRetail
                  ? '${Formatters.rupiah(product.retailPrice)}/${product.retailUnit.toLowerCase()} · ${product.stockSummary}'
                  : 'Stok ${product.stockSummary}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                color: product.isCriticalStock ? AppColors.red : context.textMuted,
                fontWeight: product.isCriticalStock ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    Formatters.rupiah(product.allowRetail ? product.retailPrice : product.sellPrice),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: context.textMain),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: context.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Center(child: FigmaIcon(FigmaIcons.add, size: 18, color: context.primaryColor)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopCartPanel extends StatelessWidget {
  final TextEditingController cashCtrl;
  final VoidCallback onPay;
  const _DesktopCartPanel({required this.cashCtrl, required this.onPay});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final items = store.cartItems;
    final total = store.cartTotal;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Keranjang',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.textMain),
                      ),
                    ),
                    const SizedBox(width: 6),
                    StatusPill(
                      label: '${store.cartItemCount} item',
                      bgColor: context.inputBg,
                      textColor: context.textMuted,
                      borderColor: context.outlineCol,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              TextButton(
                onPressed: () => showAddManualCartDialog(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('+ Manual', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
              ),
              if (items.isNotEmpty)
                IconButton(
                  onPressed: store.clearCart,
                  tooltip: 'Kosongkan Keranjang',
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                  icon: const FigmaIcon(FigmaIcons.delete, size: 18, color: AppColors.red),
                ),
            ],
          ),
        ),
        Divider(color: context.outlineCol),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FigmaIcon(FigmaIcons.shoppingBag, size: 40, color: context.textMuted),
                      const SizedBox(height: 8),
                      Text('Keranjang masih kosong', style: TextStyle(fontWeight: FontWeight.w700, color: context.textMain)),
                      const SizedBox(height: 4),
                      Text('Ketuk produk di sebelah kiri untuk mulai.', style: TextStyle(fontSize: 12, color: context.textMuted)),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    final item = items[idx];
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.inputBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: context.outlineCol),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.displayName, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: context.textMain)),
                                Text(Formatters.rupiah(item.unitPrice), style: TextStyle(fontSize: 11.5, color: context.textMuted)),
                              ],
                            ),
                          ),
                          _MiniQtyBtn(
                            icon: item.quantity == 1 ? FigmaIcons.delete : FigmaIcons.remove,
                            danger: item.quantity == 1,
                            onTap: () => store.updateCartQty(item.key, -1),
                          ),
                          InkWell(
                            onTap: () => showManualQtyDialog(context, item),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 28),
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              child: Text(
                                '${item.quantity}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: context.primaryColor,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                          _MiniQtyBtn(
                            icon: FigmaIcons.add,
                            onTap: () {
                              final ok = store.updateCartQty(item.key, 1);
                              if (!ok) {
                                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Stok ${item.product.name} sudah maksimal'),
                                    backgroundColor: AppColors.amberDark,
                                    duration: const Duration(milliseconds: 1000),
                                  ),
                                );
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          Text(Formatters.rupiah(item.subtotalPrice), style: TextStyle(fontWeight: FontWeight.w800, color: context.textMain)),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Divider(color: context.outlineCol),
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.48),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: cashCtrl,
              builder: (context, val, _) {
                final received = int.tryParse(val.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                final isCashFlow = store.checkoutMethod == PaymentMethod.cash || store.isOffline;
                final isUnderpaid = isCashFlow && items.isNotEmpty && received < total;
                final change = (received - total).clamp(0, 100000000);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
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
                        Text(Formatters.rupiah(total), style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: context.textMain)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _MethodToggle(
                            label: 'Cash',
                            icon: FigmaIcons.cash,
                            selected: store.checkoutMethod == PaymentMethod.cash,
                            onTap: () => store.setCheckoutMethod(PaymentMethod.cash),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MethodToggle(
                            label: 'QRIS',
                            icon: FigmaIcons.qris,
                            selected: store.checkoutMethod == PaymentMethod.qris && !store.isOffline,
                            disabled: store.isOffline,
                            onTap: store.isOffline ? null : () => store.setCheckoutMethod(PaymentMethod.qris),
                          ),
                        ),
                      ],
                    ),
                    if (isCashFlow) ...[
                      const SizedBox(height: 10),
                      TextField(
                        controller: cashCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Uang Diterima (Rp)',
                          hintText: 'Masukkan nominal',
                          prefixText: 'Rp ',
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _NominalChip(label: 'Pas', onTap: () => cashCtrl.text = '$total'),
                          const SizedBox(width: 6),
                          _NominalChip(label: '30rb', onTap: () => cashCtrl.text = '30000'),
                          const SizedBox(width: 6),
                          _NominalChip(label: '50rb', onTap: () => cashCtrl.text = '50000'),
                          const SizedBox(width: 6),
                          _NominalChip(label: '100rb', onTap: () => cashCtrl.text = '100000'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isUnderpaid ? AppColors.redSoft : context.primaryColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: isUnderpaid ? Border.all(color: AppColors.redBorder) : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isUnderpaid ? 'Uang Kurang' : 'Kembalian',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: isUnderpaid ? AppColors.red : context.primaryColor,
                              ),
                            ),
                            Text(
                              isUnderpaid ? Formatters.rupiah(total - received) : Formatters.rupiah(change),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: isUnderpaid ? AppColors.red : context.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: (items.isEmpty || isUnderpaid) ? null : onPay,
                      icon: const FigmaIcon(FigmaIcons.checkCircle, size: 18),
                      label: Text('Bayar · ${Formatters.rupiah(total)}'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptySearchCard extends StatelessWidget {
  final String query;
  final String storeName;
  final VoidCallback onReset;
  final VoidCallback onAddNew;

  const _EmptySearchCard({
    required this.query,
    required this.storeName,
    required this.onReset,
    required this.onAddNew,
  });

  @override
  Widget build(BuildContext context) {
    final label = query.trim().isEmpty ? 'Kategori Ini' : '"${query.trim()}"';
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 460),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.outlineCol),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: context.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(child: FigmaIcon(FigmaIcons.searchOff, size: 32, color: context.primaryColor)),
              ),
              const SizedBox(height: 16),
              Text(
                'Produk $label Belum Terdaftar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.textMain),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Barang belum ada di katalog $storeName. Tambahkan langsung agar bisa segera dijual di kasir.',
                style: TextStyle(fontSize: 13, color: context.textMuted, height: 1.45),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onAddNew,
                  icon: const FigmaIcon(FigmaIcons.add, size: 18),
                  label: const Text('Tambah Barang Baru'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: onReset,
                child: Text('Reset Pencarian', style: TextStyle(fontWeight: FontWeight.w600, color: context.primaryColor)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String price;
  final bool selected;
  final VoidCallback onTap;

  const _UnitOptionCard({
    required this.title,
    required this.subtitle,
    required this.price,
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
          color: selected ? context.primaryColor.withValues(alpha: 0.08) : context.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? context.primaryColor : context.outlineCol, width: selected ? 1.8 : 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: context.textMain)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: TextStyle(fontSize: 11.5, color: context.textMuted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              price,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: selected ? context.primaryColor : context.textMain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final FigmaIconData icon;
  final bool filled;
  final VoidCallback onTap;
  const _StepButton({required this.icon, required this.filled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: filled ? context.primaryColor : context.inputBg,
          borderRadius: BorderRadius.circular(9),
          border: filled ? null : Border.all(color: context.outlineCol),
        ),
        child: Center(child: FigmaIcon(icon, size: 18, color: filled ? Colors.white : context.textMain)),
      ),
    );
  }
}

class _MiniQtyBtn extends StatelessWidget {
  final FigmaIconData icon;
  final VoidCallback onTap;
  final bool danger;
  const _MiniQtyBtn({required this.icon, required this.onTap, this.danger = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: danger ? AppColors.redSoft : context.cardBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: danger ? AppColors.redBorder : context.outlineCol),
        ),
        child: Center(child: FigmaIcon(icon, size: 14, color: danger ? AppColors.red : context.textMain)),
      ),
    );
  }
}

class _MethodToggle extends StatelessWidget {
  final String label;
  final FigmaIconData icon;
  final bool selected;
  final bool disabled;
  final VoidCallback? onTap;

  const _MethodToggle({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : context.inputBg,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: selected ? AppColors.navy : context.outlineCol),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FigmaIcon(icon, size: 16, color: selected ? Colors.white : (disabled ? context.textMuted : context.textMain)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : (disabled ? context.textMuted : context.textMain),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopCategoryCard extends StatelessWidget {
  final String label;
  final FigmaIconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _DesktopCategoryCard({
    required this.label,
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
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? context.primaryColor : context.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? context.primaryColor : context.outlineCol,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FigmaIcon(
              icon,
              size: 20,
              color: selected ? Colors.white : context.textMuted,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? Colors.white : context.textMain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NominalChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _NominalChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: context.inputBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: context.outlineCol),
          ),
          alignment: Alignment.center,
          child: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: context.textMain)),
        ),
      ),
    );
  }
}
