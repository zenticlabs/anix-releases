/// A published version of the app (the release's `latest.json`), offered to
/// installs older than [versionCode].
class AppUpdate {
  const AppUpdate({
    required this.versionCode,
    required this.versionName,
    required this.apkUrl,
    required this.sha256,
    this.notes = const {},
    this.sizeBytes,
  });

  /// Android's versionCode (the `+N` of pubspec's version).
  final int versionCode;
  final String versionName;
  final String apkUrl;

  /// Hex SHA-256 of the APK; the download is checked against it.
  final String sha256;

  /// What changed, by language code (`en`, `pt`, `es`), shown as is.
  final Map<String, String> notes;
  final int? sizeBytes;

  /// The notes in [languageCode], else English, else any; empty when none.
  String notesFor(String languageCode) =>
      notes[languageCode] ?? notes['en'] ?? notes.values.firstOrNull ?? '';

  /// A map of language code to text; a plain string counts as English.
  static Map<String, String> _parseNotes(Object? json) {
    if (json is String) {
      final text = json.trim();
      return text.isEmpty ? const {} : {'en': text};
    }
    if (json is! Map<String, dynamic>) return const {};
    return {
      for (final MapEntry(:key, :value) in json.entries)
        if (value is String && value.trim().isNotEmpty) key: value.trim(),
    };
  }

  /// Null when [json] lacks anything needed to install it.
  static AppUpdate? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final code = json['versionCode'];
    final name = json['versionName'];
    final url = json['apkUrl'];
    final sha = json['sha256'];
    if (code is! int || name is! String || url is! String || sha is! String) {
      return null;
    }
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || sha.length != 64) return null;
    final size = json['sizeBytes'];
    return AppUpdate(
      versionCode: code,
      versionName: name,
      apkUrl: url,
      sha256: sha,
      notes: _parseNotes(json['notes']),
      sizeBytes: size is int && size > 0 ? size : null,
    );
  }
}

/// The version this phone runs.
class InstalledVersion {
  const InstalledVersion({
    required this.versionCode,
    required this.versionName,
  });

  final int versionCode;
  final String versionName;
}

/// Why an update failed. Views turn it into text with
/// `context.l10n.errorText(error)`.
enum AppUpdateErrorCode { offline, downloadFailed, corruptDownload }

class AppUpdateException implements Exception {
  const AppUpdateException(this.code, {this.detail});

  final AppUpdateErrorCode code;
  final String? detail;

  @override
  String toString() =>
      'AppUpdateException(${code.name}${detail == null ? '' : ': $detail'})';
}
