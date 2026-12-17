import 'package:web/web.dart' as web;

bool isAndroidWeb() {
  return web.window.navigator.userAgent.toLowerCase().contains("android");
}
