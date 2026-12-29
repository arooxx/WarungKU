import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_icon.dart';
import '../../core/widgets/store_scope.dart';
import '../../core/widgets/user_avatar.dart';
import '../inventory/product_form_screen.dart';
import '../inventory/products_screen.dart';
import '../inventory/stock_categories_screens.dart';
import '../pos/pos_screen.dart';
import '../reports/dashboard_screen.dart';
import '../reports/transactions_reports_screens.dart';
import '../settings/admin_screens.dart';
import '../settings/theme_settings_screen.dart';

class MainShell extends StatefulWidget {
  final String initialRoute;
  final VoidCallback onLogout;

  const MainShell({
    super.key,
    this.initialRoute = 'kasir',
    required this.onLogout,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late String _route;

  @override
  void initState() {
    super.initState();
    _route = widget.initialRoute;
  }

  static const _ownerOnlyRoutes = {'laporan', 'pegawai', 'info'};

  void _go(String route) {
    final isOwner = StoreScope.read(context).isOwner;
    if (!isOwner && _ownerOnlyRoutes.contains(route)) {
      setState(() => _route = 'kasir');
      return;
    }
    setState(() => _route = route);
  }

  String _routeTitle(String route, String storeName) {
    switch (route) {
      case 'dashboard':
        return 'Dashboard';
      case 'barang':
        return 'Manajemen Barang';
      case 'kategori':
        return 'Kategori Barang';
      case 'penjualan':
        return 'Riwayat Penjualan';
      case 'laporan':
        return 'Laporan';
      case 'pegawai':
        return 'Pegawai';
      case 'info':
        return 'Info Warung';
      case 'tema':
        return 'Tema & Warna';
      case 'profil':
        return 'Profil Pengguna';
      case 'menu':
        return 'Menu Lainnya';
      default:
        return storeName;
    }
  }

  Widget _buildBody() {
    final isOwner = StoreScope.of(context).isOwner;
    final effectiveRoute = (!isOwner && _ownerOnlyRoutes.contains(_route)) ? 'kasir' : _route;
    switch (effectiveRoute) {
      case 'kasir':
        return PosScreen(
          onAddProductRequested: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ProductFormScreen()),
          ),
          onOpenDashboard: () => _go('dashboard'),
          onOpenProfile: () => _go('profil'),
        );
      case 'dashboard':
        return DashboardScreen(
          onOpenReports: () => _go('laporan'),
          onOpenTransactions: () => _go('penjualan'),
          onOpenCashier: () => _go('kasir'),
        );
      case 'barang':
        return const ProductsScreen();
      case 'kategori':
        return const CategoriesScreen();
      case 'penjualan':
        return const TransactionsScreen();
      case 'laporan':
        return const ReportsScreen();
      case 'pegawai':
        return const EmployeesScreen();
      case 'info':
        return const StoreInfoScreen();
      case 'tema':
        return const ThemeSettingsScreen();
      case 'profil':
        return ProfileScreen(onLogoutConfirmed: widget.onLogout);
      case 'menu':
      default:
        return MobileMoreMenuScreen(onSelectRoute: _go, onLogout: widget.onLogout);
    }
  }

  int _mobileNavIndex() {
    switch (_route) {
      case 'kasir':
        return 0;
      case 'dashboard':
        return 1;
      case 'barang':
        return 2;
      case 'penjualan':
        return 3;
      default:
        return 4;
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 720;

    if (!isWide) {
      // Mobile AppBar + Body + 5-item Bottom Navigation matching Mobile UI Figma
      final mobileIdx = _mobileNavIndex();
      return Scaffold(
        backgroundColor: context.pageBg,
        appBar: _route == 'kasir'
            ? AppBar(
                backgroundColor: context.cardBg,
                surfaceTintColor: Colors.transparent,
                centerTitle: false,
                titleSpacing: 16,
                title: const WarungBrandMark(iconSize: 30, showWordmark: true),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: InkWell(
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
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: store.isOffline ? AppColors.amberSoft : context.inputBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: store.isOffline ? AppColors.amberBorder : context.outlineCol),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FigmaIcon(
                              store.isOffline ? FigmaIcons.offline : FigmaIcons.warung,
                              size: 15,
                              color: store.isOffline ? AppColors.amberDark : context.primaryColor,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              store.isOffline
                                  ? (store.pendingSyncCount > 0 ? 'Offline (${store.pendingSyncCount})' : 'Offline')
                                  : (store.pendingSyncCount > 0 ? 'Sync (${store.pendingSyncCount})' : store.storeInfo.name),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: store.isOffline ? AppColors.amberDark : context.textMain,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : AppBar(
                backgroundColor: context.cardBg,
                surfaceTintColor: Colors.transparent,
                leading: mobileIdx == 4 && _route != 'menu'
                    ? IconButton(
                        icon: const FigmaIcon(FigmaIcons.arrowBack, size: 20),
                        onPressed: () => _go('menu'),
                      )
                    : null,
                title: Text(
                  _routeTitle(_route, store.storeInfo.name),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Center(
                      child: StatusPill(
                        label: store.isOwner ? 'Pemilik' : 'Kasir',
                        bgColor: context.primaryColor.withValues(alpha: 0.12),
                        textColor: context.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
        body: _buildBody(),
        bottomNavigationBar: NavigationBar(
          height: 66,
          backgroundColor: context.cardBg,
          indicatorColor: context.primaryColor.withValues(alpha: 0.14),
          selectedIndex: mobileIdx,
          onDestinationSelected: (idx) {
            const routes = ['kasir', 'dashboard', 'barang', 'penjualan', 'menu'];
            _go(routes[idx]);
          },
          destinations: const [
            NavigationDestination(icon: FigmaIcon(FigmaIcons.kasir, size: 20), selectedIcon: FigmaIcon(FigmaIcons.kasir, size: 20), label: 'Kasir'),
            NavigationDestination(icon: FigmaIcon(FigmaIcons.dashboard, size: 20), selectedIcon: FigmaIcon(FigmaIcons.dashboard, size: 20), label: 'Dashboard'),
            NavigationDestination(icon: FigmaIcon(FigmaIcons.barang, size: 20), selectedIcon: FigmaIcon(FigmaIcons.barang, size: 20), label: 'Barang'),
            NavigationDestination(icon: FigmaIcon(FigmaIcons.penjualan, size: 20), selectedIcon: FigmaIcon(FigmaIcons.penjualan, size: 20), label: 'Penjualan'),
            NavigationDestination(icon: FigmaIcon(FigmaIcons.menu, size: 20), label: 'Menu'),
          ],
        ),
      );
    }

    // Desktop Layout: Kasir renders its integrated Figma Desktop topbar + split workspace directly!
    if (_route == 'kasir') {
      return Scaffold(
        backgroundColor: context.pageBg,
        body: _buildBody(),
      );
    }

    return Scaffold(
      backgroundColor: context.pageBg,
      body: Row(
        children: [
          Container(
            width: 240,
            decoration: BoxDecoration(
              color: context.cardBg,
              border: Border(right: BorderSide(color: context.outlineCol)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 20, 16, 18),
                  child: WarungBrandMark(iconSize: 34, subtitle: store.storeInfo.name),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      _SideSectionLabel('MENU UTAMA'),
                      _SideItem('Kasir', FigmaIcons.kasir, _route == 'kasir', () => _go('kasir')),
                      _SideItem('Dashboard', FigmaIcons.dashboard, _route == 'dashboard', () => _go('dashboard')),
                      _SideItem('Barang', FigmaIcons.barang, _route == 'barang', () => _go('barang')),
                      _SideItem('Kategori', FigmaIcons.kategori, _route == 'kategori', () => _go('kategori')),
                      _SideItem('Penjualan', FigmaIcons.penjualan, _route == 'penjualan', () => _go('penjualan')),
                      if (store.isOwner)
                        _SideItem('Laporan', FigmaIcons.laporan, _route == 'laporan', () => _go('laporan')),
                      const SizedBox(height: 14),
                      _SideSectionLabel('ADMIN'),
                      if (store.isOwner) ...[
                        _SideItem('Pegawai', FigmaIcons.pegawai, _route == 'pegawai', () => _go('pegawai')),
                        _SideItem('Info Warung', FigmaIcons.warung, _route == 'info', () => _go('info')),
                      ],
                      _SideItem('Tema & Warna', FigmaIcons.palette, _route == 'tema', () => _go('tema')),
                      _SideItem('Profile', FigmaIcons.person, _route == 'profil', () => _go('profil')),
                    ],
                  ),
                ),
                Divider(color: context.outlineCol),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      UserAvatar(
                        name: store.currentUserName,
                        avatarBase64: store.currentUserAvatarBase64,
                        radius: 18,
                        fontSize: 12,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(store.currentUserName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: context.textMain)),
                            Text(store.isOwner ? 'Pemilik' : 'Kasir', style: TextStyle(fontSize: 11, color: context.textMuted)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: widget.onLogout,
                        icon: FigmaIcon(FigmaIcons.logout, size: 18, color: context.textMuted),
                        tooltip: 'Keluar',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}

class _SideSectionLabel extends StatelessWidget {
  final String text;
  const _SideSectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Text(
        text,
        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.7, color: context.textMuted),
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  final String label;
  final FigmaIconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _SideItem(this.label, this.icon, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? context.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            children: [
              FigmaIcon(icon, size: 19, color: selected ? Colors.white : context.textMain),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? Colors.white : context.textMain,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
