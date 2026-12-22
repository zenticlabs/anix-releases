import 'dart:io' show Platform;

import 'package:anix/core/config/app_language.dart';
import 'package:flutter/services.dart';

/// Android 13+'s per-app language, so the choice made in AniX and the one in
/// the system settings (Apps > AniX > Language) are the same setting.
class AppLocaleService {
  const AppLocaleService();

  static const _channel = MethodChannel('app.anix.anilist/app_locale');

  // Host tests run as "android" but have no activity to answer the channel.
  static bool get _onAndroid => Platform.isAndroid;

  /// The language set for the app in the system, or null when the platform
  /// has no per-app language (Android 12 and older, tests).
  Future<AppLanguage?> read() async {
    if (!_onAndroid) return null;
    try {
      final tag = await _channel.invokeMethod<String>('get');
      return tag == null ? null : AppLanguage.fromTag(tag);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Sets the app's language in the system; false when unsupported.
  Future<bool> write(AppLanguage language) async {
    if (!_onAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('set', language.platformTag) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
