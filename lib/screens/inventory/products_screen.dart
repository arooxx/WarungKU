import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/store_scope.dart';
import '../../core/widgets/warung_widgets.dart';
import '../../data/models/product.dart';
import 'product_form_screen.dart';
import '../pos/scan_screen.dart';
import 'stock_categories_screens.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  int _filterTab = 0; // 0: Semua, 1: Hampir Habis, 2: Bisa Satuan
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    final list = store.products.where((p) {
      if (_filterTab == 1 && !p.isCriticalStock) return false;
      if (_filterTab == 2 && !p.allowRetail) return false;
      if (_query.isNotEmpty &&
          !p.name.toLowerCase().contains(_query.toLowerCase()) &&
          !p.barcode.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    final actionButtons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ScanScreen()),
          ),
          icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
          label: const Text('Scan Stok'),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const StockInScreen()),
          ),
          icon: const Icon(Icons.add_box_outlined, size: 18),
          label: const Text('+ Stok'),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ProductFormScreen()),
          ),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Tambah Barang'),
        ),
      ],
    );

    return Column(
      children: [
        Container(
          padding: EdgeInsets.fromLTRB(isWide ? 24 : 16, 14, isWide ? 24 : 16, 12),
          decoration: BoxDecoration(
            color: context.cardBg,
            border: Border(bottom: BorderSide(color: context.outlineCol)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isWide)
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Manajemen Barang', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: context.textMain)),
                          Text(
                            '${store.products.length} barang terdaftar · ${store.criticalProducts.length} hampir habis',
                            style: TextStyle(fontSize: 12.5, color: context.textMuted),
                          ),
                        ],
                      ),
                    ),
                    actionButtons,
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Manajemen Barang', style: TextStyle(fontSize: 18.5, fontWeight: FontWeight.w800, color: context.textMain)),
                    Text(
                      '${store.products.length} barang terdaftar · ${store.criticalProducts.length} hampir habis',
                      style: TextStyle(fontSize: 12, color: context.textMuted),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: actionButtons,
                    ),
                  ],
                ),
              const SizedBox(height: 12),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Cari nama barang atau barcode...',
                  prefixIcon: Icon(Icons.search_rounded, size: 19),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _TabChip(
                      label: 'Semua (${store.products.length})',
                      selected: _filterTab == 0,
                      onTap: () => setState(() => _filterTab = 0),
                    ),
                    const SizedBox(width: 8),
                    _TabChip(
                      label: 'Hampir Habis (${store.criticalProducts.length})',
                      selected: _filterTab == 1,
                      onTap: () => setState(() => _filterTab = 1),
                    ),
                    const SizedBox(width: 8),
                    _TabChip(
                      label: 'Bisa Satuan (${store.retailProducts.length})',
                      selected: _filterTab == 2,
                      onTap: () => setState(() => _filterTab = 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 46, color: context.textMuted),
                        const SizedBox(height: 10),
                        Text(
                          'Tidak ada barang yang sesuai',
                          style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.textMain),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Coba ubah kata kunci pencarian atau filter tab.',
                          style: TextStyle(fontSize: 12.5, color: context.textMuted),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: EdgeInsets.all(isWide ? 24 : 16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) {
                    final p = list[idx];
                    return _InventoryRowCard(
                      product: p,
                      showProfit: store.isOwner,
                      isWide: isWide,
                      onEdit: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => ProductFormScreen(initialProduct: p)),
                      ),
                      onRestock: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => StockInScreen(initialProduct: p)),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _InventoryRowCard extends StatelessWidget {
  final Product product;
  final bool showProfit;
  final bool isWide;
  final VoidCallback onEdit;
  final VoidCallback onRestock;

  const _InventoryRowCard({
    required this.product,
    required this.showProfit,
    required this.isWide,
    required this.onEdit,
    required this.onRestock,
  });

  @override
  Widget build(BuildContext context) {
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: onRestock,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          child: const Text('+ Stok'),
        ),
        const SizedBox(width: 4),
        OutlinedButton(
          onPressed: onEdit,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(60, 36),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: const Text('Edit'),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.outlineCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: product.imageAsset != null
                    ? Image.asset(product.imageAsset!, width: 54, height: 54, fit: BoxFit.cover)
                    : Container(
                        width: 54,
                        height: 54,
                        color: context.inputBg,
                        child: Icon(Icons.inventory_2_outlined, color: context.textMuted),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(product.name, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: context.textMain)),
                        if (product.allowRetail)
                          const StatusPill(label: 'Bisa Satuan', bgColor: AppColors.amberSoft, textColor: AppColors.amberDark),
                        if (product.isOutOfStock)
                          const StatusPill(label: 'Habis', bgColor: AppColors.redSoft, textColor: AppColors.red)
                        else if (product.isCriticalStock)
                          const StatusPill(label: 'Kritis', bgColor: AppColors.redSoft, textColor: AppColors.red),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      showProfit
                          ? 'Modal ${Formatters.rupiah(product.hpp)} · Jual ${Formatters.rupiah(product.sellPrice)} · Laba ${Formatters.rupiah(product.profitPerPack, signed: true)}'
                          : 'Harga Jual ${Formatters.rupiah(product.sellPrice)} / ${product.unit}',
                      style: TextStyle(fontSize: 12, color: context.textMuted),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Stok: ${product.stockSummary} (Min ${product.minStock})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: product.isCriticalStock ? AppColors.red : context.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (isWide) actions,
            ],
          ),
          if (!isWide) ...[
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerRight, child: actions),
          ],
        ],
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? context.primaryColor : context.inputBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? context.primaryColor : context.outlineCol),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : context.textMain,
          ),
        ),
      ),
    );
  }
}
