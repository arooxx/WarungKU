import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warungku_pos/core/theme/app_colors.dart';
import 'package:warungku_pos/core/utils/formatters.dart';
import 'package:warungku_pos/core/utils/pdf_exporter.dart';
import 'package:warungku_pos/core/widgets/figma_icon.dart';
import 'package:warungku_pos/core/widgets/product_image.dart';
import 'package:warungku_pos/core/widgets/store_scope.dart';
import 'package:warungku_pos/core/widgets/warung_widgets.dart';
import 'package:warungku_pos/data/models/cart_item.dart';
import 'package:warungku_pos/data/models/product.dart';
import 'package:warungku_pos/data/models/user_employee.dart';
import 'package:warungku_pos/data/state/warung_store.dart';
import 'package:warungku_pos/main.dart';
import 'package:warungku_pos/screens/inventory/product_form_screen.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('WarungStore starts with empty cart and computes cart, HPP, Laba, manual items, and retail/pack stock accurately', () {
    final store = WarungStore();
    expect(store.cartItemCount, 0);
    expect(store.cartTotal, 0);

    final aqua = store.products.firstWhere((p) => p.id == 'p1');
    final indomie = store.products.firstWhere((p) => p.id == 'p2');
    final goodDay = store.products.firstWhere((p) => p.id == 'p4');
    expect(store.addToCart(aqua, qty: 2), isTrue);
    expect(store.addToCart(indomie, qty: 3), isTrue);
    expect(store.addToCart(goodDay, isRetail: true, qty: 1), isTrue);
    expect(store.cartItemCount, 6);
    expect(store.cartTotal, 24500);

    // Manual custom item & manual qty update
    expect(store.addManualCustomToCart(name: 'Es Batu', unitPrice: 1000, qty: 3), isTrue);
    expect(store.cartItemCount, 9);
    expect(store.cartTotal, 27500);

    expect(store.setCartQty('p1_utama', 4), isTrue); // +2 Aqua -> Rp 27.500 + 12.000 = 39.500
    expect(store.cartTotal, 39500);

    final tx = store.completeCheckout(method: PaymentMethod.cash, cashReceived: 50000);
    expect(tx.code, '#240065');
    expect(tx.totalOmzet, 39500);
    expect(tx.change, 10500);
    expect(tx.totalLaba, greaterThan(0));
    expect(store.cartItemCount, 0);

    // Aqua 24 -> 20, Indomie 48 -> 45, Good Day 24 renceng - 1 sachet -> 23 renceng + 9 sachet
    final aquaAfter = store.products.firstWhere((p) => p.id == 'p1');
    final indomieAfter = store.products.firstWhere((p) => p.id == 'p2');
    final goodDayAfter = store.products.firstWhere((p) => p.id == 'p4');
    expect(aquaAfter.stock, 20);
    expect(indomieAfter.stock, 45);
    expect(goodDayAfter.stock, 23);
    expect(goodDayAfter.retailRemainder, 9);
    expect(goodDayAfter.totalRetailUnits, 239);

    // Guard against adding more than available stock (Minyak Goreng 1L stock = 3)
    final minyak = store.products.firstWhere((p) => p.id == 'p3');
    expect(store.addToCart(minyak, qty: 3), isTrue);
    expect(store.addToCart(minyak, qty: 1), isFalse);
  });

  test('WarungStore persists categories, employees, password, avatar, stock history, and store info', () async {
    final store1 = WarungStore();
    expect(store1.addCategory('Es Krim'), isTrue);
    expect(store1.addCategory('es krim'), isFalse);
    store1.updateStoreInfo(store1.storeInfo.copyWith(name: 'Warung Berkah Jaya'));
    store1.updateEmployeeStatus('e1', AccountStatus.aktif);
    store1.addStock(productId: 'p3', qtyAdded: 10, note: 'Restok uji');
    store1.setCustomColors(primary: const Color(0xFF05A66B));
    expect(store1.changePassword(oldPassword: 'wrong', newPassword: 'abcd'), isFalse);
    expect(store1.changePassword(oldPassword: 'warungku123', newPassword: 'baru123'), isTrue);
    store1.updateAvatarBase64(base64Encode([1, 2, 3, 4]));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final store2 = WarungStore();
    await store2.loadPersisted();
    expect(store2.categories, contains('Es Krim'));
    expect(store2.storeInfo.name, 'Warung Berkah Jaya');
    expect(store2.employees.firstWhere((e) => e.id == 'e1').status, AccountStatus.aktif);
    expect(store2.stockHistory.first.note, 'Restok uji');
    expect(store2.selectedPresetId, 'custom');
    expect(store2.primaryColor.toARGB32(), 0xFF05A66B);
    expect(store2.ownerPassword, 'baru123');
    expect(store2.currentUserAvatarBase64, isNotNull);

    // Reject / delete employee removes it permanently
    final beforeCount = store2.employees.length;
    store2.removeEmployee('e1');
    expect(store2.employees.length, beforeCount - 1);
    expect(store2.employees.where((e) => e.id == 'e1'), isEmpty);
  });

  test('PdfExporter generates valid PDF bytes for all 4 report tabs', () async {
    final store = WarungStore();
    for (var tab = 0; tab < 4; tab++) {
      final bytes = await PdfExporter.buildReportPdf(store: store, tabIndex: tab);
      expect(bytes.length, greaterThan(500));
      expect(utf8.decode(bytes.sublist(0, 4)), '%PDF');
    }
  });

  test('Formatters format Indonesian Rupiah and initials cleanly', () {
    expect(Formatters.rupiah(18500), 'Rp 18.500');
    expect(Formatters.rupiah(4000, signed: true), '+Rp 4.000');
    expect(Formatters.initials('Uung Suhanan'), 'US');
    expect(Formatters.initials('A'), 'A');
    expect(Formatters.initials(''), 'WK');
  });

  testWidgets('Mobile walkthrough: Scan adds stock to inventory (not cart), Checkout QRIS + Manual qty, & Receipt', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WarungKuApp());
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('Aplikasi Kasir & Manajemen Stok UMKM'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    // Login fields start empty so user fills manually
    final loginFields = find.byType(TextField);
    expect((tester.widget<TextField>(loginFields.at(0))).controller?.text, '');
    expect((tester.widget<TextField>(loginFields.at(1))).controller?.text, '');
    await tester.enterText(loginFields.at(0), 'uung');
    await tester.enterText(loginFields.at(1), 'warungku123');
    expect(find.text('WarungKU POS · Aplikasi Kasir UMKM Indonesia'), findsNothing);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    // Cart starts empty on Kasir screen
    expect(find.text('Keranjang kosong · Ketuk produk'), findsOneWidget);

    // Add 3 items manually by tapping products before Scan test (Aqua x1, Indomie x2)
    await tester.tap(find.text('Aqua Botol 1.5L'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Indomie Goreng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Indomie Goreng'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('3 item di keranjang'), findsOneWidget);

    // 1. Scan Barcode: existing product adds stock to Manajemen Barang; unknown barcode creates new product with price & stock
    await tester.tap(find.byWidgetPredicate((w) => w is FigmaIcon && w.icon == FigmaIcons.scan));
    await tester.pumpAndSettle();
    expect(find.text('Scan Tambah Stok'), findsOneWidget);

    await tester.tap(find.text('Input Kode'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '8990001112223');
    await tester.tap(find.text('Cari Barang'));
    await tester.pumpAndSettle();

    // Unknown barcode automatically opens ProductFormScreen with barcode pre-filled
    expect(find.text('Tambah Barang Baru'), findsOneWidget);
    expect(find.textContaining('8990001112223'), findsWidgets);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pilih Barang'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Barang (Manajemen Stok)'), findsOneWidget);

    await tester.tap(find.text('Minyak Goreng 1L'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah Stok Barang'), findsOneWidget);
    expect(find.text('Stok: 3 → 4 botol'), findsOneWidget);

    await tester.tap(find.text('Tambahkan Stok'));
    await tester.pumpAndSettle();
    // Let the confirmation SnackBar dismiss before tapping the bottom cart bar
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Cart still has the 3 tapped items (Scan did NOT add to cart)
    expect(find.text('3 item di keranjang'), findsOneWidget);

    // 2. Checkout QRIS flow -> Receipt
    await tester.tap(find.text('Bayar →'));
    await tester.pumpAndSettle();
    expect(find.text('Keranjang Belanja'), findsOneWidget);
    expect(find.text('+ Manual'), findsOneWidget);

    // Reduce item
    await tester.tap(find.byWidgetPredicate((w) => w is FigmaIcon && w.icon == FigmaIcons.remove).first);
    await tester.pumpAndSettle();

    // Switch to QRIS
    await tester.tap(find.text('QRIS'));
    await tester.pumpAndSettle();
    expect(find.text('QRIS Dinamis di Layar HP'), findsOneWidget);

    await tester.tap(find.textContaining('Tampilkan QRIS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Menunggu pembayaran masuk...'), findsOneWidget);
    expect(find.text('Konfirmasi Lunas'), findsOneWidget);
    final qrisBadge = tester.widget<SignatureStatusBadge>(find.byType(SignatureStatusBadge));
    expect(qrisBadge.isSuccess, isFalse);
    expect(qrisBadge.color, AppColors.amber);

    await tester.tap(find.text('Konfirmasi Lunas'));
    await tester.pumpAndSettle();
    expect(find.text('Pembayaran Berhasil'), findsOneWidget);
    final receiptBadge = tester.widget<SignatureStatusBadge>(find.byType(SignatureStatusBadge));
    expect(receiptBadge.isSuccess, isTrue);
    expect(find.text('Bagikan'), findsOneWidget);

    await tester.tap(find.text('Transaksi Baru'));
    await tester.pumpAndSettle();
    expect(find.text('Rp 0'), findsOneWidget);
  });

  testWidgets('Desktop walkthrough: Dashboard Metode Pembayaran, Laporan Export PDF, Pegawai Detail & Reject Delete, Profile Password', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WarungKuApp());
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'uung');
    await tester.enterText(find.byType(TextField).at(1), 'warungku123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    // Manual cart input button present
    expect(find.text('+ Manual'), findsOneWidget);

    // Dashboard includes Figma layout: KPI cards, 7-day chart, Metode Pembayaran, Transaksi Terbaru, Stok Kritis, Install APK
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Pendapatan Hari Ini'), findsOneWidget);
    expect(find.text('Grafik Penjualan 7 Hari'), findsOneWidget);
    expect(find.text('Metode Pembayaran Hari Ini'), findsOneWidget);
    expect(find.text('Transaksi Terbaru'), findsOneWidget);
    expect(find.text('Stok Kritis'), findsOneWidget);
    expect(find.text('Install APK · v1.0.0'), findsOneWidget);
    expect(find.text('Buka Kasir'), findsOneWidget);

    // Open Install APK dropdown -> displays App Info & Version -> tap version to install/download
    await tester.tap(find.text('Install APK · v1.0.0'));
    await tester.pumpAndSettle();
    expect(find.text('Info Aplikasi · WarungKU POS'), findsOneWidget);
    expect(find.text('Versi v1.0.0 (Build 1)'), findsOneWidget);
    await tester.tap(find.text('Versi v1.0.0 (Build 1)'));
    await tester.pumpAndSettle();

    // Laporan includes Export PDF
    await tester.tap(find.text('Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Export PDF'), findsOneWidget);

    // Pegawai: Detail & Tolak deletes account
    await tester.tap(find.text('Pegawai'));
    await tester.pumpAndSettle();
    expect(find.text('Rizky Pratama'), findsOneWidget);
    await tester.tap(find.text('Detail').first);
    await tester.pumpAndSettle();
    expect(find.text('Transaksi Ditangani'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tolak').first);
    await tester.pumpAndSettle();
    expect(find.text('Tolak & Hapus Akun?'), findsOneWidget);
    await tester.tap(find.text('Ya, Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Rizky Pratama'), findsNothing);

    // Profile: Ganti Foto Profil & Ganti Password
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Ganti Foto Profil'), findsOneWidget);
    expect(find.text('Ganti Password'), findsOneWidget);

    // Tema & Warna
    await tester.tap(find.text('Tema & Warna'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gelap').first);
    await tester.pumpAndSettle();
  });

  testWidgets('RBAC: Kasir login hides Laporan, Pegawai, Info Warung, and Laba; Pending account is blocked', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WarungKuApp());
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pumpAndSettle();

    // Pending employee cannot log in yet
    await tester.enterText(find.byType(TextField).at(0), 'rizky_kasir');
    await tester.enterText(find.byType(TextField).at(1), 'warungku123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.textContaining('menunggu persetujuan'), findsOneWidget);

    // Active Kasir can log in and sees restricted RBAC UI
    await tester.tap(find.text('Kasir'));
    await tester.enterText(find.byType(TextField).at(0), 'muslim');
    await tester.enterText(find.byType(TextField).at(1), 'warungku123');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard Pegawai (Kasir)'), findsOneWidget);
    expect(find.textContaining('Laba '), findsNothing);
    expect(find.text('Laporan'), findsNothing);
    expect(find.text('Pegawai'), findsNothing);
    expect(find.text('Info Warung'), findsNothing);
  });

  testWidgets('WarungKuApp renders Desktop layout cleanly on compact Safari window (840x620)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(840, 620);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WarungKuApp());
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'uung');
    await tester.enterText(find.byType(TextField).at(1), 'warungku123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Keranjang'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
  });

  test('Product.imageBase64 serializes and persists in WarungStore', () async {
    const sampleB64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
    final store = WarungStore();

    const created = Product(
      id: 'p_foto_test',
      name: 'Kopi Susu Botol',
      category: 'Minuman',
      barcode: '899000111222',
      hpp: 4000,
      sellPrice: 6000,
      unit: 'Botol',
      stock: 12,
      imageAsset: 'assets/images/products/aqua1500.jpg',
      imageBase64: sampleB64,
    );
    store.saveProduct(created);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final reloaded = WarungStore();
    await reloaded.loadPersisted();
    final found = reloaded.products.where((p) => p.barcode == '899000111222').firstOrNull;
    expect(found, isNotNull);
    expect(found!.imageBase64, sampleB64);

    final cleared = found.copyWith(clearImageBase64: true);
    expect(cleared.imageBase64, isNull);
  });

  testWidgets('ProductFormScreen shows Foto Produk upload UI and ProductImageBox renders custom base64 photo', (WidgetTester tester) async {
    const sampleB64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
    final store = WarungStore();

    await tester.pumpWidget(
      StoreScope(
        store: store,
        child: const MaterialApp(
          home: ProductFormScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Foto Produk'), findsOneWidget);
    expect(find.text('Pilih Foto'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ProductImageBox(
            imageBase64: sampleB64,
            width: 72,
            height: 72,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('SplashScreen follows Figma 3 stages (Blue Ikon -> Memuat -> Siap) on Desktop & Mobile', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const WarungKuApp());
    expect(find.text('Aplikasi Kasir & Manajemen Stok UMKM'), findsNothing);

    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    expect(find.text('Aplikasi Kasir & Manajemen Stok UMKM'), findsOneWidget);
    expect(find.text('Memuat data Warung Berkah...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    expect(find.text('Siap digunakan'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsOneWidget);
  });
}
