import 'package:flutter/services.dart';

class UrlHelper {
  // Open URL using platform channel (no external package needed)
  static Future<void> openUrl(String url) async {
    const platform = MethodChannel('com.ecovolt.app/url');
    try {
      await platform.invokeMethod('openUrl', {'url': url});
    } on PlatformException catch (e) {
      print("Failed to open URL: '${e.message}'.");
    }
  }

  // Open support website
  static Future<void> openSupportWebsite() async {
    await openUrl('https://www.ecovolt.ai/contact-us');
  }

  // Open main website
  static Future<void> openMainWebsite() async {
    await openUrl('https://www.ecovoltapp.com');
  }
}
