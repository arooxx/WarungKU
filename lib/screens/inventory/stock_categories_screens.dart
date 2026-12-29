import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/figma_icon.dart';
import '../../core/widgets/store_scope.dart';
import '../../core/widgets/warung_widgets.dart';
import '../../data/models/product.dart';
import '../pos/scan_screen.dart';

class StockInScreen extends StatefulWidget {
  final Product? initialProduct;
  const StockInScreen({super.key, this.initialProduct});

  @override
  State<StockInScreen> createState() => _StockInScreenState();
}

class _StockInScreenState extends State<StockInScreen> {
  String? _selectedId;
  final _qtyCtrl = TextEditingController(text: '15');
  final _noteCtrl = TextEditingController(text: 'Kulakan agen sembako pagi');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final prods = StoreScope.read(context).products;
    _selectedId ??= widget.initialProduct?.id ?? prods.first.id;
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    if (store.products.isEmpty) {
      return Scaffold(
        backgroundColor: context.pageBg,
        appBar: AppBar(title: const Text('Tambah Stok Masuk')),
        body: Center(
          child: Text('Belum ada produk terdaftar.', style: TextStyle(color: context.textMuted)),
        ),
      );
    }
    final selected = store.products.firstWhere((p) => p.id == _selectedId, orElse: () => store.products.first);
    final qty = int.tryParse(_qtyCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        title: const Text('Tambah Stok Masuk'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ScanScreen()),
            ),
            icon: const FigmaIcon(FigmaIcons.scan, size: 20),
            tooltip: 'Scan Barcode Tambah Stok',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
                DropdownButtonFormField<String>(
                  initialValue: selected.id,
                  decoration: const InputDecoration(labelText: 'Pilih Barang'),
                  items: store.products.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                  onChanged: (v) => setState(() => _selectedId = v),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.inputBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Stok saat ini → setelah tambah', style: TextStyle(fontSize: 12.5, color: context.textMuted)),
                      Text(
                        '${selected.stock} → ${selected.stock + qty} ${selected.unit.toLowerCase()}',
                        style: TextStyle(fontWeight: FontWeight.w800, color: context.primaryColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(labelText: 'Jumlah Tambahan'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(labelText: 'Keterangan (Opsional)'),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: qty <= 0
                      ? null
                      : () {
                          store.addStock(productId: selected.id, qtyAdded: qty, note: _noteCtrl.text);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('+$qty ${selected.unit} ${selected.name} ditambahkan!')),
                          );
                        },
                  icon: const FigmaIcon(FigmaIcons.add, size: 18),
                  label: const Text('Tambahkan Stok'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Riwayat Stok Masuk', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.textMain)),
          const SizedBox(height: 10),
          ...store.stockHistory.map(
            (h) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.outlineCol),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h.productName, style: TextStyle(fontWeight: FontWeight.w700, color: context.textMain)),
                        Text('${h.note} · ${Formatters.dateShort(h.createdAt)}',
                            style: TextStyle(fontSize: 12, color: context.textMuted)),
                      ],
                    ),
                  ),
                  StatusPill(
                    label: '+${h.qtyAdded} ${h.unit.toLowerCase()}',
                    bgColor: AppColors.greenSoft,
                    textColor: AppColors.greenDark,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _newCatCtrl = TextEditingController();

  @override
  void dispose() {
    _newCatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Kategori Barang', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.textMain)),
        const SizedBox(height: 4),
        Text('Kelola kategori untuk mengelompokkan produk di kasir', style: TextStyle(fontSize: 12.5, color: context.textMuted)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.outlineCol),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _newCatCtrl,
                  decoration: const InputDecoration(hintText: 'Tambah kategori baru (mis. Es Krim)'),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () {
                  final added = store.addCategory(_newCatCtrl.text);
                  if (!added) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nama kategori kosong atau sudah ada')),
                    );
                    return;
                  }
                  _newCatCtrl.clear();
                },
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(store.categories.length, (i) {
          final cat = store.categories[i];
          final count = store.products.where((p) => p.category == cat).length;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.outlineCol),
            ),
            child: Row(
              children: [
                FigmaIcon(FigmaIcons.kategori, size: 20, color: context.primaryColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cat, style: TextStyle(fontWeight: FontWeight.w700, color: context.textMain)),
                      Text('$count produk', style: TextStyle(fontSize: 12, color: context.textMuted)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    final ctrl = TextEditingController(text: cat);
                    await showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Ubah Nama Kategori'),
                        content: TextField(controller: ctrl),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                          ElevatedButton(
                            onPressed: () {
                              final ok = store.renameCategory(i, ctrl.text);
                              if (!ok) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Nama kategori tidak valid atau sudah digunakan')),
                                );
                                return;
                              }
                              Navigator.pop(ctx);
                            },
                            child: const Text('Simpan'),
                          ),
                        ],
                      ),
                    );
                    ctrl.dispose();
                  },
                  icon: const FigmaIcon(FigmaIcons.edit, size: 18),
                ),
                if (count == 0 && store.categories.length > 1)
                  IconButton(
                    onPressed: () {
                      store.deleteCategory(i);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Kategori $cat dihapus')),
                      );
                    },
                    icon: const FigmaIcon(FigmaIcons.delete, size: 18, color: AppColors.red),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
