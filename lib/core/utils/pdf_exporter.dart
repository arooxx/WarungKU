import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../data/models/cart_item.dart';
import '../../data/state/warung_store.dart';
import 'formatters.dart';

class PdfExporter {
  PdfExporter._();

  static Future<Uint8List> buildReportPdf({
    required WarungStore store,
    required int tabIndex,
  }) async {
    final doc = pw.Document();
    final now = DateTime.now();
    final tabTitles = [
      'Laporan Penjualan & Laba',
      'Laporan Stok Barang',
      'Laporan Barang Terlaris',
      'Laporan Stok Hampir Habis',
    ];
    final title = tabTitles[tabIndex.clamp(0, 3)];

    final txs = store.transactions;
    final totalHpp = txs.fold(0, (s, t) => s + t.totalHpp);
    final totalOmzet = txs.fold(0, (s, t) => s + t.totalOmzet);
    final totalLaba = totalOmzet - totalHpp;
    final marginPct = totalOmzet > 0 ? (totalLaba / totalOmzet) * 100 : 0.0;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      store.storeInfo.name,
                      style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900),
                    ),
                    if (store.storeInfo.address.isNotEmpty)
                      pw.Text(store.storeInfo.address, style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700)),
                    if (store.storeInfo.phone.isNotEmpty)
                      pw.Text('Telp/WA: ${store.storeInfo.phone}', style: const pw.TextStyle(fontSize: 9.5, color: PdfColors.grey700)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(title, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
                    pw.Text('Dicetak: ${Formatters.dateTimeFull(now)}', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                    pw.Text('Oleh: ${store.currentUserName} (${store.isOwner ? "Pemilik" : "Kasir"})',
                        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Divider(color: PdfColors.grey300, thickness: 1),
            pw.SizedBox(height: 8),
          ],
        ),
        footer: (ctx) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('WarungKU POS · ${store.storeInfo.name}', style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey600)),
            pw.Text('Halaman ${ctx.pageNumber} dari ${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey600)),
          ],
        ),
        build: (ctx) {
          final widgets = <pw.Widget>[];

          // Summary KPI row
          widgets.add(
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.blue50,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: PdfColors.blue200),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _pdfKpi('Total Transaksi', '${txs.length} transaksi'),
                  _pdfKpi('Total Penjualan', Formatters.rupiah(totalOmzet)),
                  if (store.isOwner) ...[
                    _pdfKpi('Total Modal (HPP)', Formatters.rupiah(totalHpp)),
                    _pdfKpi('Laba Bersih (${Formatters.percent(marginPct)})', Formatters.rupiah(totalLaba, signed: true)),
                  ],
                ],
              ),
            ),
          );
          widgets.add(pw.SizedBox(height: 16));

          if (tabIndex == 0) {
            final grouped = <DateTime, _PdfDaily>{};
            for (final tx in txs) {
              final d = DateTime(tx.createdAt.year, tx.createdAt.month, tx.createdAt.day);
              final row = grouped.putIfAbsent(d, () => _PdfDaily(d));
              row.count += 1;
              if (tx.method == PaymentMethod.cash) {
                row.cash += tx.totalOmzet;
              } else {
                row.qris += tx.totalOmzet;
              }
              row.hpp += tx.totalHpp;
              row.omzet += tx.totalOmzet;
            }
            final rows = grouped.values.toList()..sort((a, b) => b.date.compareTo(a.date));

            widgets.add(
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9.5, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
                cellStyle: const pw.TextStyle(fontSize: 9),
                cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                headers: [
                  'Tanggal',
                  'Transaksi',
                  'Cash',
                  'QRIS',
                  if (store.isOwner) 'Modal (HPP)',
                  'Total Penjualan',
                  if (store.isOwner) 'Laba',
                ],
                data: rows.map((r) {
                  final laba = r.omzet - r.hpp;
                  return [
                    Formatters.dateOnly(r.date),
                    '${r.count} trx',
                    Formatters.rupiah(r.cash),
                    Formatters.rupiah(r.qris),
                    if (store.isOwner) Formatters.rupiah(r.hpp),
                    Formatters.rupiah(r.omzet),
                    if (store.isOwner) Formatters.rupiah(laba, signed: true),
                  ];
                }).toList(),
              ),
            );
          } else if (tabIndex == 1) {
            widgets.add(
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9.5, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
                cellStyle: const pw.TextStyle(fontSize: 9),
                cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                headers: ['Nama Barang', 'Kategori', 'Stok', 'Min Stok', 'Status'],
                data: store.products.map((p) {
                  return [
                    p.name,
                    p.category,
                    p.stockSummary,
                    '${p.minStock} ${p.unit.toLowerCase()}',
                    p.isOutOfStock ? 'Habis' : (p.isCriticalStock ? 'Kritis' : 'Aman'),
                  ];
                }).toList(),
              ),
            );
          } else if (tabIndex == 2) {
            final agg = <String, _PdfBest>{};
            for (final tx in txs) {
              for (final item in tx.items) {
                final key = '${item.name}__${item.unit}';
                final entry = agg.putIfAbsent(
                  key,
                  () => _PdfBest(item.name, item.unit, item.unitHpp, item.unitPrice),
                );
                entry.qty += item.qty;
                entry.omzet += item.totalPrice;
                entry.laba += item.totalProfit;
              }
            }
            final best = agg.values.toList()..sort((a, b) => b.qty.compareTo(a.qty));

            widgets.add(
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9.5, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
                cellStyle: const pw.TextStyle(fontSize: 9),
                cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                headers: [
                  'Peringkat',
                  'Produk',
                  'Terjual',
                  if (store.isOwner) 'HPP',
                  'Harga Jual',
                  'Total Omzet',
                  if (store.isOwner) 'Total Laba',
                ],
                data: List.generate(best.length, (i) {
                  final b = best[i];
                  return [
                    '#${i + 1}',
                    b.name,
                    '${b.qty} ${b.unit.toLowerCase()}',
                    if (store.isOwner) Formatters.rupiah(b.unitHpp),
                    Formatters.rupiah(b.unitPrice),
                    Formatters.rupiah(b.omzet),
                    if (store.isOwner) Formatters.rupiah(b.laba, signed: true),
                  ];
                }),
              ),
            );
          } else {
            widgets.add(
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9.5, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.red700),
                cellStyle: const pw.TextStyle(fontSize: 9),
                cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                headers: ['Nama Barang', 'Kategori', 'Sisa Stok', 'Batas Minimum'],
                data: store.criticalProducts.map((p) {
                  return [p.name, p.category, p.stockSummary, '${p.minStock} ${p.unit.toLowerCase()}'];
                }).toList(),
              ),
            );
          }

          return widgets;
        },
      ),
    );

    return doc.save();
  }

  static Future<void> exportReportPdf({
    required WarungStore store,
    required int tabIndex,
  }) async {
    final bytes = await buildReportPdf(store: store, tabIndex: tabIndex);
    final stamp = DateTime.now().millisecondsSinceEpoch;
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'Laporan_WarungKU_$stamp.pdf',
    );
  }

  static Future<Uint8List> buildReceiptPdf({
    required WarungStore store,
    required TransactionRecord transaction,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(14),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Text(
              store.storeInfo.name,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            if (store.storeInfo.address.isNotEmpty)
              pw.Text(store.storeInfo.address, textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 8)),
            if (store.storeInfo.phone.isNotEmpty)
              pw.Text(store.storeInfo.phone, textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 8)),
            pw.Divider(),
            pw.Text('No: ${transaction.code}'),
            pw.Text('Tgl: ${Formatters.dateTimeFull(transaction.createdAt)}', style: const pw.TextStyle(fontSize: 8.5)),
            pw.Text('Kasir: ${transaction.cashierName}', style: const pw.TextStyle(fontSize: 8.5)),
            pw.Divider(),
            ...transaction.items.map(
              (item) => pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      child: pw.Text(
                        '${item.name}\n${item.qty} ${item.unit} x ${Formatters.rupiah(item.unitPrice)}',
                        style: const pw.TextStyle(fontSize: 8.5),
                      ),
                    ),
                    pw.Text(Formatters.rupiah(item.totalPrice), style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ),
            ),
            pw.Divider(),
            _pdfRow('Total', Formatters.rupiah(transaction.totalOmzet), bold: true),
            _pdfRow('Metode', transaction.method == PaymentMethod.qris ? 'QRIS' : 'Tunai (Cash)'),
            if (transaction.method == PaymentMethod.cash) ...[
              _pdfRow('Diterima', Formatters.rupiah(transaction.cashReceived)),
              _pdfRow('Kembalian', Formatters.rupiah(transaction.change)),
            ],
            if (store.storeInfo.receiptFooter.isNotEmpty) ...[
              pw.SizedBox(height: 8),
              pw.Text(
                store.storeInfo.receiptFooter,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(fontSize: 8, fontStyle: pw.FontStyle.italic),
              ),
            ],
          ],
        ),
      ),
    );
    return doc.save();
  }

  static Future<void> shareOrPrintReceipt({
    required WarungStore store,
    required TransactionRecord transaction,
    bool printDialog = false,
  }) async {
    final bytes = await buildReceiptPdf(store: store, transaction: transaction);
    if (printDialog) {
      await Printing.layoutPdf(onLayout: (_) async => bytes, name: 'Struk_${transaction.code}');
    } else {
      await Printing.sharePdf(bytes: bytes, filename: 'Struk_${transaction.code.replaceAll('#', '')}.pdf');
    }
  }

  static pw.Widget _pdfKpi(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700)),
        pw.SizedBox(height: 2),
        pw.Text(value, style: pw.TextStyle(fontSize: 11.5, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
      ],
    );
  }

  static pw.Widget _pdfRow(String l, String r, {bool bold = false}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(l, style: pw.TextStyle(fontSize: 9, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        pw.Text(r, style: pw.TextStyle(fontSize: 9, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      ],
    );
  }
}

class _PdfDaily {
  final DateTime date;
  int count = 0;
  int cash = 0;
  int qris = 0;
  int hpp = 0;
  int omzet = 0;
  _PdfDaily(this.date);
}

class _PdfBest {
  final String name;
  final String unit;
  final int unitHpp;
  final int unitPrice;
  int qty = 0;
  int omzet = 0;
  int laba = 0;
  _PdfBest(this.name, this.unit, this.unitHpp, this.unitPrice);
}
