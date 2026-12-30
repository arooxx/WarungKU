import 'apk_installer_stub.dart' if (dart.library.js_interop) 'apk_installer_web.dart';

/// Public APK download URL hosted alongside the Vercel web deployment.
const String kWarungKuApkDownloadUrl = '/downloads/WarungKU-POS.apk';
const String kWarungKuAppVersion = 'v1.0.0';
const String kWarungKuBuildLabel = 'Build 1';

class AppReleaseInfo {
  final String version;
  final String buildLabel;
  final String releaseDate;
  final String fileSize;
  final String notes;
  final String downloadUrl;
  final String fileName;
  final bool isLatest;

  const AppReleaseInfo({
    required this.version,
    required this.buildLabel,
    required this.releaseDate,
    required this.fileSize,
    required this.notes,
    required this.downloadUrl,
    required this.fileName,
    this.isLatest = false,
  });
}

const List<AppReleaseInfo> kWarungKuReleases = [
  AppReleaseInfo(
    version: kWarungKuAppVersion,
    buildLabel: kWarungKuBuildLabel,
    releaseDate: '29 Des 2026',
    fileSize: '71.8 MB',
    notes: 'Rilis stabil · Logo & Icon Figma, Splash 3 tahap, Scan Stok, QRIS, PDF, Upload Foto',
    downloadUrl: kWarungKuApkDownloadUrl,
    fileName: 'WarungKU-POS-v1.0.0.apk',
    isLatest: true,
  ),
];

/// Triggers an APK file download on Web; returns `false` on non-web platforms.
Future<bool> triggerApkInstallDownload({
  String url = kWarungKuApkDownloadUrl,
  String fileName = 'WarungKU-POS.apk',
}) =>
    triggerApkDownloadImpl(url, fileName);
