import 'package:anix/domain/models/media_link.dart';
import 'package:anix/l10n/app_localizations.dart';

extension MediaLinkLabel on MediaLink {
  /// The only language it is in; null when the site has several.
  String? languageLabel(AppLocalizations l10n) => switch (language) {
    final name? => apiLanguageLabel(l10n, name),
    null => null,
  };
}

/// AniList's English [name] of a language, in the app's.
String apiLanguageLabel(AppLocalizations l10n, String name) => switch (name) {
  'Arabic' => l10n.linkLanguageArabic,
  'Chinese' => l10n.linkLanguageChinese,
  'English' => l10n.linkLanguageEnglish,
  'French' => l10n.linkLanguageFrench,
  'German' => l10n.linkLanguageGerman,
  'Italian' => l10n.linkLanguageItalian,
  'Japanese' => l10n.linkLanguageJapanese,
  'Korean' => l10n.linkLanguageKorean,
  'Portuguese' => l10n.linkLanguagePortuguese,
  'Spanish' => l10n.linkLanguageSpanish,
  'Indonesian' => l10n.linkLanguageIndonesian,
  'Russian' => l10n.linkLanguageRussian,
  'Thai' => l10n.linkLanguageThai,
  'Vietnamese' => l10n.linkLanguageVietnamese,
  _ => name,
};
