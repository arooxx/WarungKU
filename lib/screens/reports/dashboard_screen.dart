import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/apk_installer.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/figma_icon.dart';
import '../../core/widgets/store_scope.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/cart_item.dart';
import '../inventory/stock_categories_screens.dart';
import '../pos/payment_screens.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onOpenReports;
  final VoidCallback onOpenTransactions;
  final VoidCallback? onOpenCashier;

  const DashboardScreen({
    super.key,
    required this.onOpenReports,
    required this.onOpenTransactions,
    this.onOpenCashier,
  });

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;
    final isMobile = width < 720;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final txs = store.transactions;

    final todayTxs = txs
        .where((t) => t.createdAt.year == today.year && t.createdAt.month == today.month && t.createdAt.day == today.day)
        .toList();
    final monthTxs = txs
        .where((t) => t.createdAt.year == now.year && t.createdAt.month == now.month)
        .toList();

    final todayOmzet = todayTxs.fold(0, (s, t) => s + t.totalOmzet);
    final todayLaba = todayTxs.fold(0, (s, t) => s + t.totalLaba);
    final monthOmzet = monthTxs.fold(0, (s, t) => s + t.totalOmzet);
    final totalOmzet = txs.fold(0, (s, t) => s + t.totalOmzet);

    final todayCashTxs = todayTxs.where((t) => t.method == PaymentMethod.cash).toList();
    final todayQrisTxs = todayTxs.where((t) => t.method == PaymentMethod.qris).toList();
    final todayCashOmzet = todayCashTxs.fold(0, (s, t) => s + t.totalOmzet);
    final todayQrisOmzet = todayQrisTxs.fold(0, (s, t) => s + t.totalOmzet);

    // For Donut chart: show today's breakdown if today has transactions, else overall recorded breakdown
    final chartCashOmzet = todayOmzet > 0
        ? todayCashOmzet
        : txs.where((t) => t.method == PaymentMethod.cash).fold(0, (s, t) => s + t.totalOmzet);
    final chartQrisOmzet = todayOmzet > 0
        ? todayQrisOmzet
        : txs.where((t) => t.method == PaymentMethod.qris).fold(0, (s, t) => s + t.totalOmzet);

    // Mobile Kasir view matching Figma Mobile "Dashboard Pegawai"
    if (isMobile && !store.isOwner) {
      return _MobileKasirDashboard(
        todayOmzet: todayOmzet,
        todayCount: todayTxs.length,
        todayCashOmzet: todayCashOmzet,
        todayQrisOmzet: todayQrisOmzet,
        onOpenCashier: onOpenCashier,
        onOpenTransactions: onOpenTransactions,
      );
    }

    // Build 7-day rolling revenue chart from live transactions
    final startDay = today.subtract(const Duration(days: 6));
    final dayStats = List.generate(7, (i) {
      final d = startDay.add(Duration(days: i));
      final omzet = txs
          .where((t) => t.createdAt.year == d.year && t.createdAt.month == d.month && t.createdAt.day == d.day)
          .fold(0, (s, t) => s + t.totalOmzet);
      return (dateLabel: Formatters.ddMm(d), weekdayLabel: Formatters.weekdayShort(d), omzet: omzet);
    });
    final maxDayOmzet = dayStats.fold(0, (m, d) => d.omzet > m ? d.omzet : m);

    final weeklyChartCard = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.outlineCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Grafik Penjualan 7 Hari',
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.textMain),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Total pemasukan harian ${Formatters.ddMm(startDay)} – ${Formatters.ddMm(today)}',
                      style: TextStyle(fontSize: 12, color: context.textMuted),
                    ),
                  ],
                ),
              ),
              if (store.isOwner)
                InkWell(
                  onTap: onOpenReports,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: context.primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Laporan Lengkap',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.primaryColor),
                        ),
                        const SizedBox(width: 4),
                        FigmaIcon(FigmaIcons.arrowForward, size: 15, color: context.primaryColor),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 175,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(dayStats.length, (i) {
                final d = dayStats[i];
                final factor = maxDayOmzet > 0 ? (d.omzet / maxDayOmzet).clamp(0.10, 1.0) : 0.12;
                final isToday = i == dayStats.length - 1;
                final barOpacity = isToday ? 1.0 : (0.28 + (i * 0.09)).clamp(0.28, 0.78);
                return _BarDay(
                  label: isWide ? d.dateLabel : d.weekdayLabel,
                  valueLabel: d.omzet > 0 ? Formatters.compactRupiah(d.omzet).replaceFirst('Rp ', '') : '0',
                  factor: factor,
                  color: context.primaryColor.withValues(alpha: barOpacity),
                );
              }),
            ),
          ),
        ],
      ),
    );

    final paymentChartCard = _PaymentMethodChartCard(
      subtitle: todayOmzet > 0 ? 'Perbandingan Cash & QRIS hari ini' : 'Perbandingan Cash & QRIS tercatat',
      cashOmzet: chartCashOmzet,
      qrisOmzet: chartQrisOmzet,
      onTap: onOpenTransactions,
    );

    final recentTransactionsCard = _RecentTransactionsCard(
      transactions: txs.take(4).toList(),
      onViewAll: onOpenTransactions,
    );

    final criticalStockCard = _CriticalStockCard(
      products: store.criticalProducts,
      onRestock: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const StockInScreen()),
      ),
    );

    return ListView(
      padding: EdgeInsets.all(isWide ? 24 : 16),
      children: [
        // Top Header: Title + Subtitle + "Install APK" + "+ Buka Kasir"
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.isOwner ? 'Dashboard' : 'Dashboard Pegawai (Kasir)',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: context.textMain),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Ringkasan ${store.storeInfo.name} · ${Formatters.dateOnly(now)}',
                    style: TextStyle(fontSize: 12.5, color: context.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                const _InstallApkButton(),
                if (onOpenCashier != null)
                  ElevatedButton.icon(
                    onPressed: onOpenCashier,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                    ),
                    icon: const FigmaIcon(FigmaIcons.add, size: 18),
                    label: const Text('Buka Kasir'),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Top 4 KPI Cards matching Figma Desktop & Mobile
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 760 ? 4 : 2;
            final cards = <Widget>[
              _KpiCard(
                title: 'Pendapatan Hari Ini',
                value: Formatters.rupiah(todayOmzet),
                icon: FigmaIcons.cash,
                iconColor: context.primaryColor,
                iconBg: context.primaryColor.withValues(alpha: 0.10),
                accent: context.primaryColor,
                pillLabel: store.isOwner
                    ? 'Laba ${Formatters.rupiah(todayLaba, signed: true)}'
                    : '${todayTxs.length} transaksi hari ini',
                pillBg: context.primaryColor.withValues(alpha: 0.10),
                pillColor: context.primaryColor,
                onTap: onOpenTransactions,
              ),
              _KpiCard(
                title: 'Pendapatan Bulan Ini',
                value: Formatters.rupiah(monthOmzet > 0 ? monthOmzet : totalOmzet),
                icon: FigmaIcons.wallet,
                iconColor: context.primaryColor,
                iconBg: context.primaryColor.withValues(alpha: 0.10),
                accent: context.textMain,
                sub: '${Formatters.monthYear(now)} · ${store.storeInfo.name}',
                onTap: store.isOwner ? onOpenReports : onOpenTransactions,
              ),
              _KpiCard(
                title: 'Transaksi Hari Ini',
                value: '${todayTxs.length}',
                icon: FigmaIcons.penjualan,
                iconColor: context.primaryColor,
                iconBg: context.primaryColor.withValues(alpha: 0.10),
                accent: context.textMain,
                sub: '${todayCashTxs.length} Cash · ${todayQrisTxs.length} QRIS',
                onTap: onOpenTransactions,
              ),
              _KpiCard(
                title: 'Stok Hampir Habis',
                value: '${store.criticalProducts.length} barang',
                icon: FigmaIcons.warning,
                iconColor: AppColors.red,
                iconBg: AppColors.redSoft,
                accent: AppColors.red,
                sub: store.criticalProducts.isEmpty ? 'Semua stok aman' : 'Perlu segera restok hari ini',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const StockInScreen()),
                ),
              ),
            ];
            return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: isWide ? 1.80 : 1.45,
              children: cards,
            );
          },
        ),
        const SizedBox(height: 16),

        // Middle Row: 7-Day Bar Chart (Left) + Payment Method Donut Chart (Right)
        if (isWide)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 7, child: weeklyChartCard),
                const SizedBox(width: 14),
                Expanded(flex: 4, child: paymentChartCard),
              ],
            ),
          )
        else ...[
          weeklyChartCard,
          const SizedBox(height: 14),
          paymentChartCard,
        ],
        const SizedBox(height: 16),

        // Bottom Row: Transaksi Terbaru (Left) + Stok Kritis (Right)
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: recentTransactionsCard),
              const SizedBox(width: 14),
              Expanded(flex: 2, child: criticalStockCard),
            ],
          )
        else ...[
          recentTransactionsCard,
          const SizedBox(height: 14),
          criticalStockCard,
        ],
      ],
    );
  }
}

class _MobileKasirDashboard extends StatelessWidget {
  final int todayOmzet;
  final int todayCount;
  final int todayCashOmzet;
  final int todayQrisOmzet;
  final VoidCallback? onOpenCashier;
  final VoidCallback onOpenTransactions;

  const _MobileKasirDashboard({
    required this.todayOmzet,
    required this.todayCount,
    required this.todayCashOmzet,
    required this.todayQrisOmzet,
    required this.onOpenCashier,
    required this.onOpenTransactions,
  });

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final recent = store.transactions.take(4).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, ${store.currentUserName}',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.textMain),
                  ),
                  Text(
                    'Kasir · ${store.storeInfo.name}',
                    style: TextStyle(fontSize: 12.5, color: context.textMuted),
                  ),
                ],
              ),
            ),
            const _InstallApkButton(compact: true),
            const SizedBox(width: 8),
            UserAvatar(
              name: store.currentUserName,
              avatarBase64: store.currentUserAvatarBase64,
              radius: 20,
              fontSize: 13,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.primaryColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Penjualan Shift Anda Hari Ini', style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                Formatters.rupiah(todayOmzet),
                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _ShiftMetric('Transaksi', '$todayCount trx')),
                  Expanded(child: _ShiftMetric('Tunai (Cash)', Formatters.rupiah(todayCashOmzet))),
                  Expanded(child: _ShiftMetric('QRIS', Formatters.rupiah(todayQrisOmzet))),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (onOpenCashier != null)
          ElevatedButton.icon(
            onPressed: onOpenCashier,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.navy),
            icon: const FigmaIcon(FigmaIcons.kasir, size: 18),
            label: const Text('Buka Kasir Sekarang'),
          ),
        const SizedBox(height: 16),
        _RecentTransactionsCard(
          title: 'Transaksi Terakhir Anda',
          transactions: recent,
          onViewAll: onOpenTransactions,
        ),
      ],
    );
  }
}

class _InstallApkButton extends StatefulWidget {
  final bool compact;
  const _InstallApkButton({this.compact = false});

  @override
  State<_InstallApkButton> createState() => _InstallApkButtonState();
}

class _InstallApkButtonState extends State<_InstallApkButton> {
  bool _isOpen = false;
  AppReleaseInfo _selected = kWarungKuReleases.first;

  Future<void> _downloadRelease(AppReleaseInfo rel) async {
    setState(() {
      _isOpen = false;
      _selected = rel;
    });
    final started = await triggerApkInstallDownload(
      url: rel.downloadUrl,
      fileName: rel.fileName,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          started
              ? 'Mengunduh ${rel.fileName} (${rel.version}) — buka file setelah selesai untuk install di Android.'
              : 'Info Aplikasi: WarungKU POS ${rel.version} (${rel.buildLabel}) · Unduh APK via web di $kWarungKuApkDownloadUrl',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = widget.compact;
    final height = compact ? 36.0 : 42.0;

    return Theme(
      data: Theme.of(context).copyWith(
        popupMenuTheme: PopupMenuThemeData(
          color: context.cardBg,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      child: PopupMenuButton<AppReleaseInfo>(
        tooltip: 'Info Aplikasi & Install APK',
        offset: Offset(0, height + 6),
        elevation: 6,
        padding: EdgeInsets.zero,
        color: context.cardBg,
        constraints: const BoxConstraints(minWidth: 270, maxWidth: 310),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: context.outlineCol),
        ),
        onOpened: () => setState(() => _isOpen = true),
        onCanceled: () => setState(() => _isOpen = false),
        onSelected: _downloadRelease,
        itemBuilder: (ctx) => <PopupMenuEntry<AppReleaseInfo>>[
          PopupMenuItem<AppReleaseInfo>(
            enabled: false,
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    FigmaIcon(FigmaIcons.info, size: 15, color: context.primaryColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Info Aplikasi · WarungKU POS',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: context.textMain,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Versi saat ini: $kWarungKuAppVersion ($kWarungKuBuildLabel)',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: context.textMain),
                ),
                const SizedBox(height: 1),
                Text(
                  'Klik versi di bawah untuk mengunduh & install APK:',
                  style: TextStyle(fontSize: 11, color: context.textMuted),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(height: 1),
          ...kWarungKuReleases.map((rel) {
            final isSelected = rel.version == _selected.version;
            return PopupMenuItem<AppReleaseInfo>(
              value: rel,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                decoration: BoxDecoration(
                  color: isSelected
                      ? context.primaryColor.withValues(alpha: 0.14)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Versi ${rel.version} (${rel.buildLabel})',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: context.textMain,
                                ),
                              ),
                              if (rel.isLatest)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.greenSoft,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Terbaru',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.greenDark,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${rel.releaseDate} · ${rel.fileSize}',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.textMuted),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            rel.notes,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 10.5, color: context.textMuted, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: FigmaIcon(
                        isSelected ? FigmaIcons.check : FigmaIcons.download,
                        size: 16,
                        color: isSelected ? context.primaryColor : context.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
        child: Container(
          height: height,
          padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 13),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: _isOpen ? context.primaryColor : context.outlineCol,
              width: _isOpen ? 1.6 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FigmaIcon(
                FigmaIcons.download,
                size: compact ? 15 : 17,
                color: _isOpen ? context.primaryColor : context.textMain,
              ),
              const SizedBox(width: 6),
              Text(
                compact ? 'Install ${_selected.version}' : 'Install APK · ${_selected.version}',
                style: TextStyle(
                  fontSize: compact ? 12 : 13,
                  fontWeight: FontWeight.w700,
                  color: context.textMain,
                ),
              ),
              const SizedBox(width: 6),
              FigmaIcon(
                FigmaIcons.chevronDown,
                size: compact ? 14 : 16,
                color: _isOpen ? context.primaryColor : context.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShiftMetric extends StatelessWidget {
  final String label;
  final String value;
  const _ShiftMetric(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        const SizedBox(height: 2),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final FigmaIconData icon;
  final Color iconColor;
  final Color iconBg;
  final Color accent;
  final String? sub;
  final String? pillLabel;
  final Color? pillBg;
  final Color? pillColor;
  final VoidCallback onTap;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.accent,
    required this.onTap,
    this.sub,
    this.pillLabel,
    this.pillBg,
    this.pillColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.outlineCol),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: context.textMuted, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Center(child: FigmaIcon(icon, size: 16, color: iconColor)),
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: accent),
              ),
            ),
            if (pillLabel != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  pillLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: pillColor),
                ),
              )
            else if (sub != null)
              Text(
                sub!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, color: context.textMuted),
              ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodChartCard extends StatelessWidget {
  final String subtitle;
  final int cashOmzet;
  final int qrisOmzet;
  final VoidCallback onTap;

  const _PaymentMethodChartCard({
    required this.subtitle,
    required this.cashOmzet,
    required this.qrisOmzet,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final totalOmzet = cashOmzet + qrisOmzet;
    final cashRatio = totalOmzet > 0 ? cashOmzet / totalOmzet : 0.5;
    final qrisRatio = totalOmzet > 0 ? qrisOmzet / totalOmzet : 0.5;
    final cashPct = (cashRatio * 100).round();
    final qrisPct = totalOmzet > 0 ? 100 - cashPct : 50;

    final cashColor = context.isDark ? const Color(0xFF94A3B8) : AppColors.navy;
    final qrisColor = context.primaryColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.outlineCol),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Metode Pembayaran Hari Ini',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.textMain),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: context.textMuted, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 18),
            Center(
              child: SizedBox(
                width: 128,
                height: 128,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(128, 128),
                      painter: _DonutChartPainter(
                        cashRatio: totalOmzet > 0 ? cashRatio : 0.0,
                        qrisRatio: totalOmzet > 0 ? qrisRatio : 0.0,
                        cashColor: cashColor,
                        qrisColor: qrisColor,
                        trackColor: context.outlineCol,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(fontSize: 11, color: context.textMuted, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Formatters.compactRupiah(totalOmzet),
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: context.textMain),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _LegendRow(
              color: cashColor,
              label: 'Cash ($cashPct%)',
              amount: Formatters.rupiah(cashOmzet),
              amountColor: context.textMain,
            ),
            const SizedBox(height: 8),
            _LegendRow(
              color: qrisColor,
              label: 'QRIS ($qrisPct%)',
              amount: Formatters.rupiah(qrisOmzet),
              amountColor: qrisColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final String amount;
  final Color amountColor;

  const _LegendRow({
    required this.color,
    required this.label,
    required this.amount,
    required this.amountColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textMain),
          ),
        ),
        Text(
          amount,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: amountColor),
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final double cashRatio;
  final double qrisRatio;
  final Color cashColor;
  final Color qrisColor;
  final Color trackColor;

  _DonutChartPainter({
    required this.cashRatio,
    required this.qrisRatio,
    required this.cashColor,
    required this.qrisColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 20.0;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    if (cashRatio <= 0 && qrisRatio <= 0) return;

    const startAngle = -math.pi / 2;
    final cashSweep = (math.pi * 2) * cashRatio;
    final qrisSweep = (math.pi * 2) * qrisRatio;

    if (cashSweep > 0) {
      final p1 = Paint()
        ..color = cashColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, cashSweep, false, p1);
    }

    if (qrisSweep > 0) {
      final p2 = Paint()
        ..color = qrisColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle + cashSweep, qrisSweep, false, p2);
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.cashRatio != cashRatio ||
      oldDelegate.qrisRatio != qrisRatio ||
      oldDelegate.cashColor != cashColor ||
      oldDelegate.qrisColor != qrisColor;
}

class _BarDay extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double factor;
  final Color color;

  const _BarDay({
    required this.label,
    required this.valueLabel,
    required this.factor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                valueLabel,
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: context.textMuted),
              ),
            ),
            const SizedBox(height: 5),
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: factor,
                  widthFactor: 0.72,
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(4)),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 7),
            Text(label, style: TextStyle(fontSize: 11, color: context.textMuted, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _RecentTransactionsCard extends StatelessWidget {
  final String title;
  final List<TransactionRecord> transactions;
  final VoidCallback onViewAll;

  const _RecentTransactionsCard({
    this.title = 'Transaksi Terbaru',
    required this.transactions,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.outlineCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.textMain),
                ),
              ),
              OutlinedButton(
                onPressed: onViewAll,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Lihat Semua', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (transactions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text('Belum ada transaksi tercatat.', style: TextStyle(fontSize: 12.5, color: context.textMuted)),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(flex: 2, child: Text('#', style: TextStyle(fontSize: 11.5, color: context.textMuted, fontWeight: FontWeight.w600))),
                  Expanded(flex: 2, child: Text('Waktu', style: TextStyle(fontSize: 11.5, color: context.textMuted, fontWeight: FontWeight.w600))),
                  Expanded(flex: 3, child: Text('Kasir', style: TextStyle(fontSize: 11.5, color: context.textMuted, fontWeight: FontWeight.w600))),
                  Expanded(flex: 2, child: Text('Metode', style: TextStyle(fontSize: 11.5, color: context.textMuted, fontWeight: FontWeight.w600))),
                  Expanded(flex: 2, child: Text('Total', textAlign: TextAlign.right, style: TextStyle(fontSize: 11.5, color: context.textMuted, fontWeight: FontWeight.w600))),
                ],
              ),
            ),
            Divider(color: context.outlineCol),
            ...transactions.map((tx) {
              final isQris = tx.method == PaymentMethod.qris;
              return InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => ReceiptScreen(transaction: tx)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          tx.code,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textMain),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          Formatters.timeWib(tx.createdAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: context.textMuted),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          tx.cashierName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textMain),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: StatusPill(
                            label: isQris ? 'QRIS' : 'Cash',
                            bgColor: isQris ? context.primaryColor.withValues(alpha: 0.12) : context.inputBg,
                            textColor: isQris ? context.primaryColor : context.textMain,
                            borderColor: isQris ? null : context.outlineCol,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            Formatters.rupiah(tx.totalOmzet),
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: context.textMain),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _CriticalStockCard extends StatelessWidget {
  final List<dynamic> products;
  final VoidCallback onRestock;

  const _CriticalStockCard({required this.products, required this.onRestock});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.outlineCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Stok Kritis',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.textMain),
                ),
              ),
              ElevatedButton(
                onPressed: onRestock,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('+ Restok', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (products.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Semua stok barang berada di atas batas minimum.',
                style: TextStyle(fontSize: 12.5, color: context.textMuted),
              ),
            )
          else
            ...products.map((p) {
              final veryLow = p.stock <= 4;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: context.inputBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.outlineCol),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.textMain),
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusPill(
                      label: 'Sisa ${p.stock}',
                      bgColor: veryLow ? AppColors.redSoft : AppColors.amberSoft,
                      textColor: veryLow ? AppColors.red : AppColors.amberDark,
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
