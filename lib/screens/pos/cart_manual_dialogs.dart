import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/figma_icon.dart';
import '../../core/widgets/store_scope.dart';
import '../../data/models/cart_item.dart';
import '../../data/models/product.dart';

/// Opens a dialog so the cashier can type an exact quantity manually for [item].
Future<void> showManualQtyDialog(BuildContext context, CartItem item) async {
  final store = StoreScope.read(context);
  final maxPossible = item.product.isManualItem
      ? 9999
      : item.quantity + store.availableToAdd(item.product, isRetail: item.isRetail);
  final ctrl = TextEditingController(text: '${item.quantity}');

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Jumlah ${item.displayName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Masukkan jumlah (${item.unitLabel})',
              helperText: item.product.isManualItem ? null : 'Maksimal stok tersedia: $maxPossible ${item.unitLabel.toLowerCase()}',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        ElevatedButton(
          onPressed: () {
            final qty = int.tryParse(ctrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
            if (qty <= 0) {
              store.setCartQty(item.key, 0);
              Navigator.pop(ctx);
              return;
            }
            if (qty > maxPossible) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Melebihi stok tersedia ($maxPossible ${item.unitLabel.toLowerCase()})'),
                  backgroundColor: AppColors.red,
                ),
              );
              return;
            }
            store.setCartQty(item.key, qty);
            Navigator.pop(ctx);
          },
          child: const Text('Terapkan'),
        ),
      ],
    ),
  );
  ctrl.dispose();
}

/// Opens a dialog to add a product with manual qty or an uncataloged manual item to cart.
Future<void> showAddManualCartDialog(BuildContext context) async {
  final store = StoreScope.read(context);
  final availableProducts = store.products.where((p) => !p.isOutOfStock).toList();
  bool isCustomMode = availableProducts.isEmpty;
  Product? selectedProduct = availableProducts.isNotEmpty ? availableProducts.first : null;
  bool isRetail = false;

  final qtyCtrl = TextEditingController(text: '1');
  final customNameCtrl = TextEditingController();
  final customPriceCtrl = TextEditingController();
  final customUnitCtrl = TextEditingController(text: 'Pcs');

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        return Dialog(
          backgroundColor: context.cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Input Manual ke Keranjang',
                          style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: context.textMain),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const FigmaIcon(FigmaIcons.close, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (availableProducts.isNotEmpty)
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
                            child: _ModeTab(
                              label: 'Pilih Barang',
                              selected: !isCustomMode,
                              onTap: () => setModalState(() => isCustomMode = false),
                            ),
                          ),
                          Expanded(
                            child: _ModeTab(
                              label: 'Item Bebas (Manual)',
                              selected: isCustomMode,
                              onTap: () => setModalState(() => isCustomMode = true),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  if (!isCustomMode && selectedProduct != null) ...[
                    DropdownButtonFormField<String>(
                      initialValue: selectedProduct!.id,
                      decoration: const InputDecoration(labelText: 'Pilih Produk'),
                      items: availableProducts
                          .map(
                            (p) => DropdownMenuItem(
                              value: p.id,
                              child: Text('${p.name} (Stok: ${p.stockSummary})'),
                            ),
                          )
                          .toList(),
                      onChanged: (id) {
                        if (id == null) return;
                        final found = availableProducts.firstWhere((p) => p.id == id);
                        setModalState(() {
                          selectedProduct = found;
                          isRetail = false;
                        });
                      },
                    ),
                    if (selectedProduct!.allowRetail) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _ModeTab(
                              label: '${selectedProduct!.unit} (${Formatters.rupiah(selectedProduct!.sellPrice)})',
                              selected: !isRetail,
                              bordered: true,
                              onTap: () => setModalState(() => isRetail = false),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ModeTab(
                              label: '${selectedProduct!.retailUnit} (${Formatters.rupiah(selectedProduct!.retailPrice)})',
                              selected: isRetail,
                              bordered: true,
                              onTap: () => setModalState(() => isRetail = true),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Jumlah Manual (${isRetail ? selectedProduct!.retailUnit : selectedProduct!.unit})',
                        helperText:
                            'Sisa dapat ditambah: ${store.availableToAdd(selectedProduct!, isRetail: isRetail)}',
                      ),
                    ),
                  ] else ...[
                    TextField(
                      controller: customNameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Barang / Jasa',
                        hintText: 'Contoh: Es Batu / Ongkos Kirim',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: customPriceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Harga Satuan',
                              prefixText: 'Rp ',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: customUnitCtrl,
                            decoration: const InputDecoration(labelText: 'Satuan'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Jumlah'),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () {
                            final qty = int.tryParse(qtyCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                            if (qty <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Jumlah minimal 1')),
                              );
                              return;
                            }
                            if (!isCustomMode && selectedProduct != null) {
                              final ok = store.addToCart(selectedProduct!, isRetail: isRetail, qty: qty);
                              if (!ok) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Stok ${selectedProduct!.name} tidak mencukupi'),
                                    backgroundColor: AppColors.red,
                                  ),
                                );
                                return;
                              }
                              Navigator.pop(ctx);
                            } else {
                              final name = customNameCtrl.text.trim();
                              final price = int.tryParse(customPriceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                              if (name.isEmpty || price <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Nama barang dan harga satuan wajib diisi')),
                                );
                                return;
                              }
                              store.addManualCustomToCart(
                                name: name,
                                unitPrice: price,
                                qty: qty,
                                unit: customUnitCtrl.text,
                              );
                              Navigator.pop(ctx);
                            }
                          },
                          child: const Text('Tambah ke Keranjang'),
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

  qtyCtrl.dispose();
  customNameCtrl.dispose();
  customPriceCtrl.dispose();
  customUnitCtrl.dispose();
}

class _ModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final bool bordered;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
    this.bordered = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? (bordered ? context.primaryColor : context.cardBg) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: bordered ? Border.all(color: selected ? context.primaryColor : context.outlineCol) : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? (bordered ? Colors.white : context.primaryColor) : context.textMuted,
          ),
        ),
      ),
    );
  }
}
