import 'package:material_ui/material_ui.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/store_scope.dart';
import 'data/state/warung_store.dart';
import 'screens/auth/account_status_screens.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/shell/main_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WarungKuApp());
}

enum _AppStage { splash, login, register, forgot, ownerSuccess, pendingApproval, home }

class WarungKuApp extends StatefulWidget {
  const WarungKuApp({super.key});

  @override
  State<WarungKuApp> createState() => _WarungKuAppState();
}

class _WarungKuAppState extends State<WarungKuApp> {
  final WarungStore _store = WarungStore();
  _AppStage _stage = _AppStage.splash;
  String _homeInitialRoute = 'kasir';

  @override
  void initState() {
    super.initState();
    _store.loadPersisted();
  }

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: _store,
      child: AnimatedBuilder(
        animation: _store,
        builder: (context, _) {
          return MaterialApp(
            title: 'WarungKU — Kasir & Manajemen Stok UMKM',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(
              isDark: _store.isDark,
              primary: _store.primaryColor,
              soft: _store.softColor,
            ),
            home: switch (_stage) {
              _AppStage.splash => SplashScreen(
                  onFinished: () => setState(() => _stage = _AppStage.login),
                ),
              _AppStage.login => LoginScreen(
                  onLoginSuccess: () => setState(() {
                    _homeInitialRoute = 'kasir';
                    _stage = _AppStage.home;
                  }),
                  onGoRegister: () => setState(() => _stage = _AppStage.register),
                  onGoForgotPassword: () => setState(() => _stage = _AppStage.forgot),
                ),
              _AppStage.register => RegisterScreen(
                  onOwnerSuccess: () => setState(() => _stage = _AppStage.ownerSuccess),
                  onStaffPending: () => setState(() => _stage = _AppStage.pendingApproval),
                  onBackLogin: () => setState(() => _stage = _AppStage.login),
                ),
              _AppStage.forgot => ForgotPasswordScreen(
                  onBackLogin: () => setState(() => _stage = _AppStage.login),
                ),
              _AppStage.ownerSuccess => OwnerSuccessScreen(
                  onStartCashier: () => setState(() {
                    _homeInitialRoute = 'kasir';
                    _stage = _AppStage.home;
                  }),
                  onOpenDashboard: () => setState(() {
                    _homeInitialRoute = 'dashboard';
                    _stage = _AppStage.home;
                  }),
                ),
              _AppStage.pendingApproval => PendingApprovalScreen(
                  onBackLogin: () => setState(() => _stage = _AppStage.login),
                ),
              _AppStage.home => MainShell(
                  initialRoute: _homeInitialRoute,
                  onLogout: () => setState(() => _stage = _AppStage.login),
                ),
            },
          );
        },
      ),
    );
  }
}
