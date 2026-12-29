import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/figma_icon.dart';
import '../../core/widgets/product_image.dart';
import '../../core/widgets/store_scope.dart';
import '../../core/widgets/warung_widgets.dart';
import '../../data/models/product.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? initialProduct;
  final String? initialBarcode;
  const ProductFormScreen({super.key, this.initialProduct, this.initialBarcode});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _barcodeCtrl;
  late final TextEditingController _hppCtrl;
  late final TextEditingController _sellCtrl;
  late final TextEditingController _unitCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _minCtrl;
  late final TextEditingController _retailPerPackCtrl;
  late final TextEditingController _retailUnitCtrl;
  late final TextEditingController _retailPriceCtrl;

  late String _category;
  late bool _allowRetail;
  String? _imageBase64;
  bool _pickingImage = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initialProduct;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _barcodeCtrl = TextEditingController(text: p?.barcode ?? widget.initialBarcode ?? '');
    _hppCtrl = TextEditingController(text: p != null ? '${p.hpp}' : '');
    _sellCtrl = TextEditingController(text: p != null ? '${p.sellPrice}' : '');
    _unitCtrl = TextEditingController(text: p?.unit ?? 'Pcs');
    _stockCtrl = TextEditingController(text: p != null ? '${p.stock}' : '0');
    _minCtrl = TextEditingController(text: '${p?.minStock ?? 5}');
    _retailPerPackCtrl = TextEditingController(text: '${p?.retailPerPack ?? 10}');
    _retailUnitCtrl = TextEditingController(text: p?.retailUnit ?? 'Sachet');
    _retailPriceCtrl = TextEditingController(text: p != null ? '${p.retailPrice}' : '');
    _category = p?.category ?? 'Minuman';
    _allowRetail = p?.allowRetail ?? false;
    _imageBase64 = p?.imageBase64;
  }

  Future<void> _pickProductImage(ImageSource source) async {
    if (_pickingImage) return;
    setState(() => _pickingImage = true);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 640,
        maxHeight: 640,
        imageQuality: 85,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        if (!mounted) return;
        setState(() => _imageBase64 = base64Encode(bytes));
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memilih foto produk. Pastikan izin akses gambar tersedia.')),
      );
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _barcodeCtrl,
      _hppCtrl,
      _sellCtrl,
      _unitCtrl,
      _stockCtrl,
      _minCtrl,
      _retailPerPackCtrl,
      _retailUnitCtrl,
      _retailPriceCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int _num(TextEditingController c, [int fallback = 0]) =>
      int.tryParse(c.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? fallback;

  String _defaultImageForCategory(String cat) {
    switch (cat.toLowerCase()) {
      case 'makanan':
        return 'assets/images/products/indomie.jpg';
      case 'sembako':
        return 'assets/images/products/beras5kg.jpg';
      case 'obat':
        return 'assets/images/products/antangin.jpg';
      case 'rokok':
        return 'assets/images/products/suryapro.jpg';
      default:
        return 'assets/images/products/aqua1500.jpg';
    }
  }

  void _save() {
    final store = StoreScope.read(context);
    final name = _nameCtrl.text.trim();
    final sell = _num(_sellCtrl, 0);
    final hpp = widget.initialProduct != null && !store.isOwner
        ? widget.initialProduct!.hpp
        : _num(_hppCtrl, 0);

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama barang wajib diisi')),
      );
      return;
    }
    if (sell <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harga jual harus lebih dari Rp 0')),
      );
      return;
    }
    if (_allowRetail && (_num(_retailPerPackCtrl, 0) < 2 || _num(_retailPriceCtrl, 0) <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi per satuan minimal 2 dan harga ecer harus lebih dari Rp 0')),
      );
      return;
    }

    final prod = Product(
      id: widget.initialProduct?.id ?? 'p_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      category: _category,
      barcode: _barcodeCtrl.text.trim(),
      hpp: hpp,
      sellPrice: sell,
      unit: _unitCtrl.text.trim().isEmpty ? 'Pcs' : _unitCtrl.text.trim(),
      stock: _num(_stockCtrl, 0),
      minStock: _num(_minCtrl, 5),
      allowRetail: _allowRetail,
      retailPerPack: _num(_retailPerPackCtrl, 10).clamp(1, 999),
      retailUnit: _retailUnitCtrl.text.trim().isEmpty ? 'Sachet' : _retailUnitCtrl.text.trim(),
      retailPrice: _num(_retailPriceCtrl, 0),
      retailRemainder: widget.initialProduct?.retailRemainder ?? 0,
      imageAsset: widget.initialProduct?.imageAsset ?? _defaultImageForCategory(_category),
      imageBase64: _imageBase64,
    );
    store.saveProduct(prod);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${prod.name} berhasil disimpan!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    final hpp = _num(_hppCtrl);
    final sell = _num(_sellCtrl);
    final laba = sell - hpp;
    final margin = sell > 0 ? (laba / sell) * 100 : 0.0;

    final perPack = _num(_retailPerPackCtrl, 10).clamp(1, 999);
    final retailHpp = (hpp / perPack).round();
    final retailPrice = _num(_retailPriceCtrl);
    final retailProfit = retailPrice - retailHpp;

    final formColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.outlineCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Informasi Produk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.textMain)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.inputBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.outlineCol),
                ),
                child: Row(
                  children: [
                    ProductImageBox(
                      imageBase64: _imageBase64,
                      imageAsset: widget.initialProduct?.imageAsset ?? _defaultImageForCategory(_category),
                      width: 72,
                      height: 72,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Foto Produk',
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.textMain),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _imageBase64 != null
                                ? 'Foto kustom dipilih'
                                : 'Upload foto agar tampil di kasir & inventaris',
                            style: TextStyle(fontSize: 11.5, color: context.textMuted),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              OutlinedButton.icon(
                                onPressed: _pickingImage ? null : () => _pickProductImage(ImageSource.gallery),
                                icon: const FigmaIcon(FigmaIcons.galeri, size: 16),
                                label: Text(_imageBase64 != null ? 'Ganti Foto' : 'Pilih Foto'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 34),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ),
                              if (_imageBase64 != null)
                                TextButton.icon(
                                  onPressed: () => setState(() => _imageBase64 = null),
                                  icon: const FigmaIcon(FigmaIcons.delete, size: 16, color: AppColors.red),
                                  label: const Text('Hapus Foto', style: TextStyle(color: AppColors.red, fontSize: 12)),
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(0, 34),
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _nameCtrl,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Nama Barang',
                  hintText: 'mis. Indomie Goreng / Good Day 3in1',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: store.categories.contains(_category) ? _category : store.categories.first,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: store.categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _barcodeCtrl,
                      decoration: const InputDecoration(labelText: 'Kode Barcode'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Harga Modal (HPP) hanya untuk Pemilik; Kasir hanya melihat/mengisi Harga Jual
              Row(
                children: [
                  if (store.isOwner) ...[
                    Expanded(
                      child: TextField(
                        controller: _hppCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(labelText: 'Harga Modal (HPP)', prefixText: 'Rp ', hintText: '14500'),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: TextField(
                      controller: _sellCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(labelText: 'Harga Jual', prefixText: 'Rp ', hintText: '18500'),
                    ),
                  ),
                ],
              ),
              if (store.isOwner) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    color: laba >= 0 ? AppColors.greenBg : AppColors.redSoft,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: laba >= 0 ? AppColors.greenBorder : AppColors.redBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Estimasi Laba',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: laba >= 0 ? AppColors.greenDark : AppColors.red,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${Formatters.rupiah(laba, signed: true)} (${Formatters.percent(margin)})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: laba >= 0 ? AppColors.green : AppColors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _unitCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(labelText: 'Satuan Utama'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Stok Awal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _minCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Min Stok'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Penjualan Satuan (Ecer)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.outlineCol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Penjualan Satuan (Ecer)', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.textMain)),
                        const SizedBox(height: 2),
                        Text(
                          store.isOwner
                              ? 'Modal satuan: ${Formatters.rupiah(retailHpp)} · Laba: ${Formatters.rupiah(retailProfit, signed: true)}/${_retailUnitCtrl.text.toLowerCase()}'
                              : 'Aktifkan untuk menjual produk secara eceran/${_retailUnitCtrl.text.toLowerCase()}',
                          style: TextStyle(fontSize: 12, color: context.textMuted),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _allowRetail,
                    onChanged: (v) => setState(() => _allowRetail = v),
                  ),
                ],
              ),
              if (_allowRetail) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _retailPerPackCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(labelText: 'Isi / ${_unitCtrl.text}'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _retailUnitCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(labelText: 'Unit Eceran'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _retailPriceCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(labelText: 'Harga Ecer', prefixText: 'Rp '),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final previewColumn = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.outlineCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Pratinjau Kartu di Kasir',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textMain),
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(label: 'Layar Kasir', bgColor: context.primaryColor.withValues(alpha: 0.1), textColor: context.primaryColor),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 220,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.outlineCol),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_allowRetail)
                    const Align(
                      alignment: Alignment.topRight,
                      child: StatusPill(label: 'Bisa Satuan', bgColor: AppColors.amberSoft, textColor: AppColors.amberDark),
                    ),
                  const SizedBox(height: 6),
                  ProductImageBox(
                    imageBase64: _imageBase64,
                    imageAsset: widget.initialProduct?.imageAsset ?? _defaultImageForCategory(_category),
                    width: double.infinity,
                    height: 110,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _nameCtrl.text.trim().isEmpty ? 'Nama Produk' : _nameCtrl.text.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700, color: context.textMain),
                  ),
                  Text(
                    _allowRetail ? 'Ecer ${Formatters.rupiah(retailPrice)}' : 'Stok ${_stockCtrl.text}',
                    style: TextStyle(fontSize: 12, color: context.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(Formatters.rupiah(sell), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textMain)),
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: context.primaryColor.withValues(alpha: 0.12),
                        child: FigmaIcon(FigmaIcons.add, size: 16, color: context.primaryColor),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: context.pageBg,
      appBar: AppBar(
        title: Text(widget.initialProduct == null ? 'Tambah Barang Baru' : 'Edit Barang'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWide ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.initialProduct == null && (widget.initialBarcode ?? '').isNotEmpty) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cobaltSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cobaltBorder),
                ),
                child: Row(
                  children: [
                    const FigmaIcon(FigmaIcons.qris, color: AppColors.cobalt, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Barcode baru (${widget.initialBarcode}) terdeteksi! Lengkapi data & harga barang untuk menyimpannya ke Manajemen Barang.',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.cobalt),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: formColumn),
                      const SizedBox(width: 20),
                      Expanded(flex: 2, child: previewColumn),
                    ],
                  )
                : formColumn,
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: BoxDecoration(
            color: context.cardBg,
            border: Border(top: BorderSide(color: context.outlineCol)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(onPressed: _save, child: const Text('Simpan Barang')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
