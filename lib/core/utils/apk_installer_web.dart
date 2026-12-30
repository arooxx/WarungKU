import 'package:web/web.dart' as web;

Future<bool> triggerApkDownloadImpl(String url, String fileName) async {
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  return true;
}
