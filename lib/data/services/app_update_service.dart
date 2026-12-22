import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:anix/core/config/app_config.dart';
import 'package:anix/domain/models/app_update.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Raw I/O for in-app updates of sideloaded installs: the published
/// `latest.json` (GitHub Releases, not AniList, so outside the AniList
/// request budget), the APK download, Android's installer (MainActivity's
/// `app_update` channel) and the "later" choice.
class AppUpdateService {
  AppUpdateService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _channel = MethodChannel('app.anix.anilist/app_update');
  static const _postponedCodeKey = 'anix_update_postponed_code';
  static const _postponedAtKey = 'anix_update_postponed_at';

  /// The installed version; null off Android (tests) or when unknown.
  Future<InstalledVersion?> installedVersion() async {
    if (!Platform.isAndroid) return null;
    try {
      final info = await _channel.invokeMapMethod<String, Object?>('installed');
      final code = info?['versionCode'];
      final name = info?['versionName'];
      if (code is! int || name is! String) return null;
      return InstalledVersion(versionCode: code, versionName: name);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// The published manifest, or null when unreachable or malformed.
  Future<AppUpdate?> fetchLatest() async {
    try {
      final response = await _client
          .get(Uri.parse(AppConfig.updateManifestUrl))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return null;
      // GitHub serves it without a charset, which `body` reads as Latin-1.
      return AppUpdate.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } on Exception {
      return null;
    }
  }

  /// Downloads [update]'s APK to the app's cache, reporting 0–1 progress,
  /// and hands it to Android's installer once its SHA-256 matches.
  Future<void> downloadAndInstall(
    AppUpdate update, {
    required void Function(double progress) onProgress,
  }) async {
    final path = await _channel.invokeMethod<String>('downloadPath');
    if (path == null) {
      throw const AppUpdateException(AppUpdateErrorCode.downloadFailed);
    }
    final file = File(path);
    try {
      final response = await _client
          .send(http.Request('GET', Uri.parse(update.apkUrl)))
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw AppUpdateException(
          AppUpdateErrorCode.downloadFailed,
          detail: 'HTTP ${response.statusCode}',
        );
      }
      final total = response.contentLength ?? update.sizeBytes ?? 0;
      final sink = file.openWrite();
      var received = 0;
      try {
        await for (final chunk in response.stream.timeout(
          const Duration(seconds: 30),
        )) {
          sink.add(chunk);
          received += chunk.length;
          if (total > 0) onProgress((received / total).clamp(0, 1));
        }
      } finally {
        await sink.close();
      }
    } on SocketException {
      throw const AppUpdateException(AppUpdateErrorCode.offline);
    } on TimeoutException {
      throw const AppUpdateException(AppUpdateErrorCode.offline);
    } on http.ClientException {
      throw const AppUpdateException(AppUpdateErrorCode.offline);
    }
    final started = await _channel.invokeMethod<bool>('install', {
      'sha256': update.sha256,
    });
    if (started != true) {
      throw const AppUpdateException(AppUpdateErrorCode.corruptDownload);
    }
  }

  Future<({int versionCode, DateTime at})?> postponed() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getInt(_postponedCodeKey);
    final at = prefs.getInt(_postponedAtKey);
    if (code == null || at == null) return null;
    return (versionCode: code, at: DateTime.fromMillisecondsSinceEpoch(at));
  }

  Future<void> savePostponed(int versionCode, DateTime at) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_postponedCodeKey, versionCode);
    await prefs.setInt(_postponedAtKey, at.millisecondsSinceEpoch);
  }
}
