import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/store_scope.dart';
import '../../data/models/product.dart';
import '../inventory/product_form_screen.dart';

enum _ScanViewState { scanning, matched, unknownBarcode }

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final MobileScannerController _scannerController;
  final TextEditingController _qtyCtrl = TextEditingController(text: '1');
  final TextEditingController _noteCtrl = TextEditingController(text: 'Scan barcode masuk');
  final TextEditingController _manualCodeCtrl = TextEditingController();

  _ScanViewState _viewState = _ScanViewState.scanning;
  String _detectedBarcode = '';
  Product? _matchedProduct;
  int _qty = 1;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      torchEnabled: false,
      autoStart: true,
    );
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _noteCtrl.dispose();
    _manualCodeCtrl.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  void _onBarcodeDetected(BarcodeCapture capture) {
    if (_viewState != _ScanViewState.scanning) return;
    final code = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull?.trim();
    if (code == null || code.isEmpty) return;
    _handleScannedCode(code);
  }

  Future<void> _handleScannedCode(String code) async {
    final clean = code.trim();
    if (clean.isEmpty) return;
    final store = StoreScope.read(context);
    final found = store.findProductByBarcode(clean);
    if (found != null) {
      setState(() {
        _detectedBarcode = clean;
        _matchedProduct = found;
        _qty = 1;
        _qtyCtrl.text = '1';
        _noteCtrl.text = 'Scan barcode masuk';
        _viewState = _ScanViewState.matched;
      });
      return;
    }

    // Barcode is new -> open ProductFormScreen directly to create a new item (including price, HPP, stock, etc.)
    setState(() {
      _detectedBarcode = clean;
      _matchedProduct = null;
      _viewState = _ScanViewState.unknownBarcode;
    });
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductFormScreen(initialBarcode: clean),
      ),
    );
    if (!mounted) return;
    final created = store.findProductByBarcode(clean);
    if (created != null) {
      Navigator.pop(context);
    } else {
      setState(() => _viewState = _ScanViewState.scanning);
    }
  }

  Future<void> _toggleFlash() async {
    try {
      await _scannerController.toggleTorch();
      if (mounted) {
        setState(() {
          _torchOn = !_torchOn;
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Flash/lampu kamera tidak tersedia pada perangkat ini')),
      );
    }
  }

  Future<void> _scanFromGallery() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      final capture = await _scannerController.analyzeImage(picked.path);
      final code = capture?.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
      if (code != null && code.trim().isNotEmpty) {
        _handleScannedCode(code);
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barcode tidak terdeteksi pada gambar tersebut')),
      );
    } catch (_) {
      if (!mounted) return;
      _showProductOrManualPicker();
    }
  }

  Future<void> _showManualBarcodeDialog() async {
    _manualCodeCtrl.clear();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Input Kode Barcode'),
        content: TextField(
          controller: _manualCodeCtrl,
          keyboardType: TextInputType.text,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Kode Barcode',
            hintText: 'Contoh: 8992761136024',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final code = _manualCodeCtrl.text.trim();
              if (code.isEmpty) return;
              Navigator.pop(ctx);
              _handleScannedCode(code);
            },
            child: const Text('Cari Barang'),
          ),
        ],
      ),
    );
  }

  void _showProductOrManualPicker({String? attachToBarcode}) {
    final products = StoreScope.read(context).products;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                attachToBarcode != null
                    ? 'Pilih Barang untuk Barcode $attachToBarcode'
                    : 'Pilih Barang (Manajemen Stok)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textMain),
              ),
              const SizedBox(height: 4),
              Text(
                'Scan hanya menambahkan stok barang tanpa mengubah atau menginput harga.',
                style: TextStyle(fontSize: 12, color: context.textMuted),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: products.length,
                  separatorBuilder: (_, _) => Divider(height: 1, color: context.outlineCol),
                  itemBuilder: (_, i) {
                    final p = products[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: p.imageAsset != null
                            ? Image.asset(p.imageAsset!, width: 40, height: 40, fit: BoxFit.cover)
                            : Container(width: 40, height: 40, color: context.inputBg),
                      ),
                      title: Text(p.name, style: TextStyle(fontWeight: FontWeight.w600, color: context.textMain)),
                      subtitle: Text(
                        'Barcode: ${p.barcode.isEmpty ? "-" : p.barcode} · Stok: ${p.stockSummary}',
                        style: TextStyle(fontSize: 12, color: context.textMuted),
                      ),
                      trailing: Icon(Icons.add_box_outlined, color: context.primaryColor),
                      onTap: () {
                        Navigator.pop(ctx);
                        if (attachToBarcode != null && attachToBarcode.isNotEmpty) {
                          final updated = p.copyWith(barcode: attachToBarcode);
                          StoreScope.read(context).saveProduct(updated);
                          _handleScannedCode(attachToBarcode);
                        } else {
                          setState(() {
                            _detectedBarcode = p.barcode;
                            _matchedProduct = p;
                            _qty = 1;
                            _qtyCtrl.text = '1';
                            _noteCtrl.text = 'Scan barcode masuk';
                            _viewState = _ScanViewState.matched;
                          });
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _setQty(int value) {
    final safe = value < 1 ? 1 : value;
    setState(() {
      _qty = safe;
      _qtyCtrl.text = '$safe';
      _qtyCtrl.selection = TextSelection.collapsed(offset: _qtyCtrl.text.length);
    });
  }

  void _submitAddStock() {
    final prod = _matchedProduct;
    if (prod == null || _qty <= 0) return;
    final store = StoreScope.read(context);
    store.addStock(
      productId: prod.id,
      qtyAdded: _qty,
      note: _noteCtrl.text.trim().isEmpty ? 'Scan barcode masuk' : _noteCtrl.text.trim(),
    );
    final updated = store.products.firstWhere((p) => p.id == prod.id, orElse: () => prod);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('+$_qty ${prod.unit.toLowerCase()} ${prod.name} ditambahkan ke Manajemen Barang (Stok: ${updated.stockSummary})'),
        backgroundColor: AppColors.greenDark,
        duration: const Duration(milliseconds: 1800),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final liveProduct = _matchedProduct == null
        ? null
        : store.products.firstWhere((p) => p.id == _matchedProduct!.id, orElse: () => _matchedProduct!);

    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Live device camera background directly (Android & Web)
          MobileScanner(
            controller: _scannerController,
            fit: BoxFit.cover,
            onDetect: _onBarcodeDetected,
            placeholderBuilder: (_) => const ColoredBox(
              color: Color(0xFF0B1120),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.camera_alt_outlined, color: Colors.white54, size: 38),
                    SizedBox(height: 12),
                    Text(
                      'Menghubungkan kamera...',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            errorBuilder: (_, error) => ColoredBox(
              color: const Color(0xFF0B1120),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.videocam_off_outlined, color: Colors.white54, size: 46),
                      const SizedBox(height: 12),
                      const Text(
                        'Kamera belum aktif atau izin kamera ditolak',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        error.errorDetails?.message ?? 'Izinkan akses kamera pada perangkat/browser atau gunakan input barcode manual.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _scannerController.start(),
                            icon: const Icon(Icons.refresh_rounded, size: 17),
                            label: const Text('Aktifkan Kamera'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _showManualBarcodeDialog,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.white10,
                              side: const BorderSide(color: Colors.white24),
                            ),
                            icon: const Icon(Icons.keyboard_outlined, size: 17),
                            label: const Text('Input Barcode'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Subtle viewfinder scrim + reticle overlay
          IgnorePointer(
            child: Container(
              color: Colors.black.withValues(alpha: 0.28),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top camera bezel header: Back - Title - Flash
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: Row(
                    children: [
                      _BezelCircleBtn(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'Scan Tambah Stok',
                              style: TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            ValueListenableBuilder<MobileScannerState>(
                              valueListenable: _scannerController,
                              builder: (_, state, _) {
                                final active = state.isRunning;
                                return Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: active ? AppColors.brandGreen : AppColors.amber,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      active ? 'Kamera Aktif · Scan ke Manajemen Barang' : 'Menyiapkan Kamera',
                                      style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      ValueListenableBuilder<MobileScannerState>(
                        valueListenable: _scannerController,
                        builder: (_, state, _) {
                          final isFlashOn = state.torchState == TorchState.on || _torchOn;
                          return _BezelCircleBtn(
                            icon: isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                            active: isFlashOn,
                            onTap: _toggleFlash,
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Central reticle area
                if (_viewState == _ScanViewState.scanning)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomPaint(
                            size: const Size(240, 170),
                            painter: _ReticlePainter(
                              color: context.primaryColor,
                              showLaser: true,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              'Arahkan kamera ke barcode produk untuk menambah stok',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  const Spacer(),

                // Bottom camera controls when scanning
                if (_viewState == _ScanViewState.scanning)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: _BottomCamBtn(
                            icon: Icons.photo_library_outlined,
                            label: 'Galeri',
                            onTap: _scanFromGallery,
                          ),
                        ),
                        Expanded(
                          child: _BottomCamBtn(
                            icon: Icons.keyboard_outlined,
                            label: 'Input Kode',
                            onTap: _showManualBarcodeDialog,
                          ),
                        ),
                        Expanded(
                          child: _BottomCamBtn(
                            icon: Icons.inventory_2_outlined,
                            label: 'Pilih Barang',
                            onTap: () => _showProductOrManualPicker(),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Matched product bottom sheet -> ONLY adds stock to Manajemen Barang (NO price fields)
          if (_viewState == _ScanViewState.matched && liveProduct != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 480),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: context.outlineCol,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.greenSoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_rounded, size: 14, color: AppColors.greenDark),
                                SizedBox(width: 4),
                                Text(
                                  'Barcode Terdeteksi',
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.greenDark),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _detectedBarcode.isEmpty ? liveProduct.barcode : _detectedBarcode,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: context.textMuted),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Tambah Stok Barang',
                        style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: context.textMain),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: context.inputBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: context.outlineCol),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: liveProduct.imageAsset != null
                                  ? Image.asset(liveProduct.imageAsset!, width: 52, height: 52, fit: BoxFit.cover)
                                  : Container(width: 52, height: 52, color: context.cardBg),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(liveProduct.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textMain)),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Kategori: ${liveProduct.category} · Satuan: ${liveProduct.unit}',
                                    style: TextStyle(fontSize: 12, color: context.textMuted),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Stok: ${liveProduct.stock} → ${liveProduct.stock + _qty} ${liveProduct.unit.toLowerCase()}',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.primaryColor),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: context.inputBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: context.outlineCol),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Jumlah Tambahan (${liveProduct.unit})', style: TextStyle(fontSize: 11.5, color: context.textMuted)),
                                  Text(
                                    '+$_qty ${liveProduct.unit.toLowerCase()}',
                                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: context.textMain),
                                  ),
                                ],
                              ),
                            ),
                            _SheetStepBtn(
                              icon: Icons.remove_rounded,
                              filled: false,
                              onTap: () => _setQty(_qty - 1),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 54,
                              child: TextField(
                                controller: _qtyCtrl,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: context.textMain),
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                                  isDense: true,
                                ),
                                onChanged: (v) {
                                  final parsed = int.tryParse(v.replaceAll(RegExp(r'[^0-9]'), ''));
                                  if (parsed != null && parsed > 0) {
                                    setState(() => _qty = parsed);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            _SheetStepBtn(
                              icon: Icons.add_rounded,
                              filled: true,
                              onTap: () => _setQty(_qty + 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _noteCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Keterangan Stok Masuk (Opsional)',
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setState(() => _viewState = _ScanViewState.scanning),
                              child: const Text('Scan Lagi'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: _submitAddStock,
                              icon: const Icon(Icons.add_box_outlined, size: 18),
                              label: const Text('Tambahkan Stok'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Unknown barcode bottom sheet
          if (_viewState == _ScanViewState.unknownBarcode)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 480),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.amberSoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Barcode Belum Terdaftar',
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.amberDark),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _detectedBarcode,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: context.textMuted),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Kode $_detectedBarcode belum tertaut ke produk di Manajemen Barang.',
                        style: TextStyle(fontSize: 13.5, color: context.textMain, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setState(() => _viewState = _ScanViewState.scanning),
                              child: const Text('Scan Lagi'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ProductFormScreen(initialBarcode: _detectedBarcode),
                                  ),
                                );
                                if (!context.mounted) return;
                                final created = StoreScope.read(context).findProductByBarcode(_detectedBarcode);
                                if (created != null) {
                                  Navigator.pop(context);
                                }
                              },
                              child: const Text('Buat Barang Baru'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReticlePainter extends CustomPainter {
  final Color color;
  final bool showLaser;
  const _ReticlePainter({required this.color, required this.showLaser});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 34.0;
    const r = 14.0;

    canvas.drawPath(
      Path()
        ..moveTo(0, len)
        ..lineTo(0, r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..lineTo(len, 0),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width - len, 0)
        ..lineTo(size.width - r, 0)
        ..quadraticBezierTo(size.width, 0, size.width, r)
        ..lineTo(size.width, len),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - len)
        ..lineTo(0, size.height - r)
        ..quadraticBezierTo(0, size.height, r, size.height)
        ..lineTo(len, size.height),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(size.width - len, size.height)
        ..lineTo(size.width - r, size.height)
        ..quadraticBezierTo(size.width, size.height, size.width, size.height - r)
        ..lineTo(size.width, size.height - len),
      p,
    );

    if (showLaser) {
      final laser = Paint()
        ..color = color.withValues(alpha: 0.85)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(14, size.height / 2), Offset(size.width - 14, size.height / 2), laser);
    }
  }

  @override
  bool shouldRepaint(covariant _ReticlePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.showLaser != showLaser;
}

class _BezelCircleBtn extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _BezelCircleBtn({required this.icon, required this.onTap, this.active = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: active ? context.primaryColor : Colors.white.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _BottomCamBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _BottomCamBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 21),
            ),
            const SizedBox(height: 5),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _SheetStepBtn extends StatelessWidget {
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;
  const _SheetStepBtn({required this.icon, required this.filled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: filled ? context.primaryColor : context.cardBg,
          shape: BoxShape.circle,
          border: filled ? null : Border.all(color: context.outlineCol),
        ),
        child: Icon(icon, size: 18, color: filled ? Colors.white : context.textMain),
      ),
    );
  }
}
