import 'apk_installer_stub.dart' if (dart.library.js_interop) 'apk_installer_web.dart';

/// Public APK download URL hosted alongside the Vercel web deployment.
const String kWarungKuApkDownloadUrl = '/downloads/WarungKU-POS.apk';

/// Triggers an APK file download on Web; returns `false` on non-web platforms.
Future<bool> triggerApkInstallDownload() => triggerApkDownloadImpl(kWarungKuApkDownloadUrl);
