import 'package:web/web.dart' as web;

Future<bool> triggerApkDownloadImpl(String url) async {
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = 'WarungKU-POS.apk'
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  return true;
}
