/// Entry point for translated strings: `context.l10n.someKey`.
///
/// Strings live in `lib/l10n/app_<locale>.arb` (`app_en.arb` is the template);
/// `flutter gen-l10n` (run by `flutter pub get`/builds) generates
/// `AppLocalizations` from them.
library;

import 'package:anix/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

export 'package:anix/l10n/app_localizations.dart';
export 'package:anix/ui/core/l10n/anix_forum_labels.dart';
export 'package:anix/ui/core/l10n/domain_labels.dart';
export 'package:anix/ui/core/l10n/error_text.dart';
export 'package:anix/ui/core/l10n/forum_labels.dart';
export 'package:anix/ui/core/l10n/media_link_labels.dart';

extension L10nContext on BuildContext {
  /// Strings for the current locale. Falls back to English (the app's default language) when no
  /// `Localizations` is above this context (bare widget tests).
  AppLocalizations get l10n => AppLocalizations.of(this) ?? _fallback;
}

final AppLocalizations _fallback = lookupAppLocalizations(const Locale('en'));
