import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/pdf_exporter.dart';
import '../../core/widgets/figma_icon.dart';
import '../../core/widgets/store_scope.dart';
import '../../core/widgets/warung_widgets.dart';
import '../../data/models/cart_item.dart';
import '../inventory/stock_categories_screens.dart';
import '../pos/payment_screens.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  int _filter = 0; // 0: Semua, 1: Cash, 2: QRIS

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final list = store.transactions.where((t) {
      if (_filter == 1) return t.method == PaymentMethod.cash;
      if (_filter == 2) return t.method == PaymentMethod.qris;
      return true;
    }).toList();

    final cashTot = store.transactions.where((t) => t.method == PaymentMethod.cash).fold(0, (s, t) => s + t.totalOmzet);
    final qrisTot = store.transactions.where((t) => t.method == PaymentMethod.qris).fold(0, (s, t) => s + t.totalOmzet);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Penjualan Tercatat', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      Formatters.rupiah(cashTot + qrisTot),
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Cash ${Formatters.compactRupiah(cashTot)}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  Text('QRIS ${Formatters.compactRupiah(qrisTot)}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            ChoiceChip(label: const Text('Semua'), selected: _filter == 0, onSelected: (_) => setState(() => _filter = 0)),
            const SizedBox(width: 8),
            ChoiceChip(label: const Text('Cash'), selected: _filter == 1, onSelected: (_) => setState(() => _filter = 1)),
            const SizedBox(width: 8),
            ChoiceChip(label: const Text('QRIS'), selected: _filter == 2, onSelected: (_) => setState(() => _filter = 2)),
          ],
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.outlineCol),
            ),
            child: Column(
              children: [
                FigmaIcon(FigmaIcons.penjualan, size: 40, color: context.textMuted),
                const SizedBox(height: 8),
                Text('Belum ada transaksi pada filter ini', style: TextStyle(fontWeight: FontWeight.w700, color: context.textMain)),
              ],
            ),
          )
        else
          ...list.map(
            (tx) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => ReceiptScreen(transaction: tx)),
                ),
                borderRadius: BorderRadius.circular(14),
                child: Container(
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
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(tx.code, style: TextStyle(fontWeight: FontWeight.w800, color: context.textMain)),
                                StatusPill(
                                  label: tx.method == PaymentMethod.qris ? 'QRIS' : 'Cash',
                                  bgColor: tx.method == PaymentMethod.qris ? AppColors.cobaltSoft : AppColors.subtleLight,
                                  textColor: tx.method == PaymentMethod.qris ? AppColors.cobalt : AppColors.navy,
                                ),
                                if (tx.pendingSync)
                                  const StatusPill(label: 'Offline', bgColor: AppColors.amberSoft, textColor: AppColors.amberDark),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${Formatters.dateTimeFull(tx.createdAt)} · ${tx.items.length} jenis barang',
                              style: TextStyle(fontSize: 12, color: context.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Text(Formatters.rupiah(tx.totalOmzet), style: TextStyle(fontWeight: FontWeight.w800, color: context.textMain)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _tab = 0; // 0: Penjualan, 1: Stok, 2: Terlaris, 3: Hampir Habis
  bool _exporting = false;

  Future<void> _exportPdf(BuildContext context) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    final store = StoreScope.read(context);
    try {
      await PdfExporter.exportReportPdf(store: store, tabIndex: _tab);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File PDF laporan berhasil dibuat!')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengekspor PDF pada perangkat ini')),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return ListView(
      padding: EdgeInsets.all(isWide ? 24 : 16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Laporan Penjualan & Stok', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.textMain)),
                  Text(
                    'Rekap penjualan, harga modal (HPP), laba bersih, dan stok ${store.storeInfo.name}',
                    style: TextStyle(fontSize: 12.5, color: context.textMuted),
                  ),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: _exporting ? null : () => _exportPdf(context),
              icon: _exporting
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const FigmaIcon(FigmaIcons.pdf, size: 18),
              label: Text(_exporting ? 'Membuat PDF...' : 'Export PDF'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _ReportTab('Penjualan & Laba', _tab == 0, () => setState(() => _tab = 0)),
              const SizedBox(width: 8),
              _ReportTab('Stok Barang', _tab == 1, () => setState(() => _tab = 1)),
              const SizedBox(width: 8),
              _ReportTab('Barang Terlaris', _tab == 2, () => setState(() => _tab = 2)),
              const SizedBox(width: 8),
              _ReportTab('Hampir Habis', _tab == 3, () => setState(() => _tab = 3)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_tab == 0) _SalesProfitView(isOwner: store.isOwner),
        if (_tab == 1) _StockReportView(),
        if (_tab == 2) _BestSellerView(isOwner: store.isOwner),
        if (_tab == 3) _CriticalReportView(),
      ],
    );
  }
}

class _DailyRow {
  final DateTime date;
  int txCount = 0;
  int cash = 0;
  int qris = 0;
  int hpp = 0;
  int omzet = 0;

  _DailyRow(this.date);
}

class _SalesProfitView extends StatelessWidget {
  final bool isOwner;
  const _SalesProfitView({required this.isOwner});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final txs = store.transactions;
    final totalHpp = txs.fold(0, (s, t) => s + t.totalHpp);
    final totalOmzet = txs.fold(0, (s, t) => s + t.totalOmzet);
    final totalLaba = totalOmzet - totalHpp;
    final marginPct = totalOmzet > 0 ? (totalLaba / totalOmzet) * 100 : 0.0;

    final grouped = <DateTime, _DailyRow>{};
    for (final tx in txs) {
      final day = DateTime(tx.createdAt.year, tx.createdAt.month, tx.createdAt.day);
      final row = grouped.putIfAbsent(day, () => _DailyRow(day));
      row.txCount += 1;
      if (tx.method == PaymentMethod.cash) {
        row.cash += tx.totalOmzet;
      } else {
        row.qris += tx.totalOmzet;
      }
      row.hpp += tx.totalHpp;
      row.omzet += tx.totalOmzet;
    }
    final dailyRows = grouped.values.toList()..sort((a, b) => b.date.compareTo(a.date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 520;
            final kpis = <Widget>[
              if (isOwner)
                _ReportKpi('Total Modal (HPP)', Formatters.rupiah(totalHpp), 'Modal barang terjual', context.textMain),
              _ReportKpi('Total Penjualan', Formatters.rupiah(totalOmzet), '${txs.length} transaksi (Cash & QRIS)', context.primaryColor),
              if (isOwner)
                _ReportKpi('Total Laba Bersih', Formatters.rupiah(totalLaba, signed: true), 'Margin ${Formatters.percent(marginPct)} (Pemilik)', AppColors.green),
            ];
            if (narrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: kpis
                    .map((k) => Padding(padding: const EdgeInsets.only(bottom: 10), child: k))
                    .toList(),
              );
            }
            return Row(
              children: List.generate(kpis.length, (i) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: i == 0 ? 0 : 10),
                    child: kpis[i],
                  ),
                );
              }),
            );
          },
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: Container(
            decoration: BoxDecoration(
              color: context.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.outlineCol),
            ),
            child: dailyRows.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text('Belum ada transaksi tercatat.', style: TextStyle(color: context.textMuted)),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
                        child: DataTable(
                          columnSpacing: 28,
                          horizontalMargin: 20,
                          columns: [
                            const DataColumn(label: Text('Tanggal')),
                            const DataColumn(label: Text('Transaksi')),
                            const DataColumn(label: Text('Cash')),
                            const DataColumn(label: Text('QRIS')),
                            if (isOwner) const DataColumn(label: Text('Modal (HPP)')),
                            const DataColumn(label: Text('Total Penjualan')),
                            if (isOwner) const DataColumn(label: Text('Laba')),
                          ],
                          rows: dailyRows.map((r) {
                            final laba = r.omzet - r.hpp;
                            return DataRow(
                              cells: [
                                DataCell(Text(Formatters.dateOnly(r.date), style: const TextStyle(fontWeight: FontWeight.w600))),
                                DataCell(Text('${r.txCount} transaksi')),
                                DataCell(Text(Formatters.rupiah(r.cash))),
                                DataCell(Text(Formatters.rupiah(r.qris))),
                                if (isOwner) DataCell(Text(Formatters.rupiah(r.hpp))),
                                DataCell(Text(Formatters.rupiah(r.omzet), style: const TextStyle(fontWeight: FontWeight.w700))),
                                if (isOwner)
                                  DataCell(
                                    Text(
                                      Formatters.rupiah(laba, signed: true),
                                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.green),
                                    ),
                                  ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _StockReportView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.outlineCol),
      ),
      child: Column(
        children: store.products.map((p) {
          return ListTile(
            title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${p.category} · Min ${p.minStock} ${p.unit}'),
            trailing: StatusPill(
              label: '${p.stockSummary} · ${p.isOutOfStock ? "Habis" : (p.isCriticalStock ? "Kritis" : "Aman")}',
              bgColor: p.isCriticalStock ? AppColors.redSoft : AppColors.greenSoft,
              textColor: p.isCriticalStock ? AppColors.red : AppColors.greenDark,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _BestSellerAgg {
  final String name;
  final String unit;
  final int unitHpp;
  final int unitPrice;
  int qty = 0;
  int omzet = 0;
  int laba = 0;

  _BestSellerAgg({
    required this.name,
    required this.unit,
    required this.unitHpp,
    required this.unitPrice,
  });
}

class _BestSellerView extends StatelessWidget {
  final bool isOwner;
  const _BestSellerView({required this.isOwner});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final agg = <String, _BestSellerAgg>{};

    for (final tx in store.transactions) {
      for (final item in tx.items) {
        final key = '${item.name}__${item.unit}';
        final entry = agg.putIfAbsent(
          key,
          () => _BestSellerAgg(
            name: item.name,
            unit: item.unit,
            unitHpp: item.unitHpp,
            unitPrice: item.unitPrice,
          ),
        );
        entry.qty += item.qty;
        entry.omzet += item.totalPrice;
        entry.laba += item.totalProfit;
      }
    }

    final items = agg.values.toList()
      ..sort((a, b) {
        final qCmp = b.qty.compareTo(a.qty);
        return qCmp != 0 ? qCmp : b.omzet.compareTo(a.omzet);
      });

    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.outlineCol),
        ),
        child: items.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text('Belum ada data penjualan produk.', style: TextStyle(color: context.textMuted)),
                ),
              )
            : LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      columnSpacing: 28,
                      horizontalMargin: 20,
                      columns: [
                        const DataColumn(label: Text('Peringkat')),
                        const DataColumn(label: Text('Produk')),
                        const DataColumn(label: Text('Terjual')),
                        if (isOwner) const DataColumn(label: Text('Harga Modal (HPP)')),
                        const DataColumn(label: Text('Harga Jual')),
                        const DataColumn(label: Text('Total Omzet')),
                        if (isOwner) const DataColumn(label: Text('Total Laba')),
                      ],
                      rows: List.generate(items.length, (i) {
                        final it = items[i];
                        return DataRow(
                          cells: [
                            DataCell(Text('#${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800))),
                            DataCell(Text(it.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text('${it.qty} ${it.unit.toLowerCase()}')),
                            if (isOwner) DataCell(Text(Formatters.rupiah(it.unitHpp))),
                            DataCell(Text(Formatters.rupiah(it.unitPrice))),
                            DataCell(Text(Formatters.rupiah(it.omzet), style: const TextStyle(fontWeight: FontWeight.w700))),
                            if (isOwner)
                              DataCell(Text(
                                Formatters.rupiah(it.laba, signed: true),
                                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.green),
                              )),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _CriticalReportView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    if (store.criticalProducts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.outlineCol),
        ),
        child: Center(
          child: Text('Semua stok barang aman di atas batas minimum.', style: TextStyle(color: context.textMuted)),
        ),
      );
    }
    return Column(
      children: store.criticalProducts.map((p) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.redBorder),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: TextStyle(fontWeight: FontWeight.w700, color: context.textMain)),
                    Text('Sisa ${p.stockSummary} (Batas min: ${p.minStock})',
                        style: const TextStyle(fontSize: 12, color: AppColors.red, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => StockInScreen(initialProduct: p)),
                ),
                child: const Text('+ Restok'),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _ReportTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ReportTab(this.label, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? context.primaryColor : context.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? context.primaryColor : context.outlineCol),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: selected ? Colors.white : context.textMain),
        ),
      ),
    );
  }
}

class _ReportKpi extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color color;
  const _ReportKpi(this.label, this.value, this.sub, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.outlineCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11.5, color: context.textMuted, fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 3),
          Text(sub, style: TextStyle(fontSize: 11, color: context.textMuted)),
        ],
      ),
    );
  }
}
