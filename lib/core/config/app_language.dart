import 'dart:ui';

/// The app's language choice: follow the device, or one of the translations.
enum AppLanguage {
  system(null, ''),
  english('en', 'en'),
  portuguese('pt', 'pt-BR'),
  spanish('es', 'es');

  const AppLanguage(this.code, this.platformTag);

  /// The ARB language code, or null for [system].
  final String? code;

  /// The tag Android's per-app language uses ('' = follow the system).
  final String platformTag;

  /// The locale to force on the app, or null to follow the device.
  Locale? get locale => code == null ? null : Locale(code!);

  /// The choice for a stored code or an Android language tag such as
  /// "pt-BR"; anything unknown or empty means [system].
  static AppLanguage fromTag(String? tag) {
    final language = tag?.split(RegExp('[-_]')).first.toLowerCase();
    return AppLanguage.values.firstWhere(
      (l) => l.code != null && l.code == language,
      orElse: () => AppLanguage.system,
    );
  }
}
