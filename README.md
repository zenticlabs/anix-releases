<div align="center">

<a href="https://zenticlabs.github.io/anix-releases/"><img src="docs/img/icon.png" alt="AniX" width="96"></a>

# AniX for AniList

An unofficial Android app for [AniList](https://anilist.co). Track your anime and manga, find what to watch next and see what your friends are following.

[![Latest version](https://img.shields.io/github/v/release/zenticlabs/anix-releases?label=version&color=3DB4F2)](https://github.com/zenticlabs/anix-releases/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/zenticlabs/anix-releases/anix.apk?label=downloads&color=3DB4F2)](https://github.com/zenticlabs/anix-releases/releases)
![Android 7.0+](https://img.shields.io/badge/Android-7.0%2B-3DB4F2)

**[Download](https://github.com/zenticlabs/anix-releases/releases/latest)** · **[Website](https://zenticlabs.github.io/anix-releases/)** · **[Report a problem](https://github.com/zenticlabs/anix-releases/issues)**

English · [Português](README.pt.md) · [Español](README.es.md)

<img src="docs/img/en/1-list.webp" width="185" alt="My list"> <img src="docs/img/en/2-explore.webp" width="185" alt="Explore"> <img src="docs/img/en/3-detail.webp" width="185" alt="Title details"> <img src="docs/img/en/4-calendar.webp" width="185" alt="Airing calendar">

</div>

## Features

- Mark an episode or chapter with one tap, and undo it just as easily.
- Trending, seasonal and top rated titles, with search and filters.
- Airing calendar in your local time, and a notification when an episode comes out.
- A feed of what the people you follow watch and read.
- Compare your list with a friend's.
- Stats on genres, studios and scores.
- Import your list from MyAnimeList.
- English, Portuguese and Spanish. No ads.

## Install

1. On your phone, open the [latest version](https://github.com/zenticlabs/anix-releases/releases/latest) and download `anix.apk` under *Assets*.
2. Open the file. If Android asks, allow your browser or file manager to install unknown apps, then tap *Install*.
3. Sign in with your AniList account, or look around as a guest.

It needs Android 7.0 or newer on a 64-bit phone (nearly every phone from 2017 on). New versions are offered inside the app.

## Privacy

[Privacy policy](https://zenticlabs.github.io/anix-releases/privacy.html) · [Terms of use](https://zenticlabs.github.io/anix-releases/terms.html)

AniX isn't made, endorsed or run by AniList.

## Build

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart 3.12 or newer, and the Android SDK.

```bash
flutter pub get
flutter analyze
flutter test
flutter run --flavor github
```

There are two flavors: `github` (default, updates itself from GitHub releases) and `play` (Google Play).

Building a fork? Set your own AniList client id, crash-reporting key and update repository in `lib/core/config/app_config.dart`, and
change the application id, name and artwork (see [ASSETS-LICENSE.md](ASSETS-LICENSE.md)).

## Code layout

MVVM, with dependencies going `ui → data → domain`:

- `lib/domain/`: models and pure Dart logic.
- `lib/data/`: services (network, storage, notifications) and the repositories on top of them.
- `lib/ui/`: shared widgets and theme in `core/`, one folder per feature in `features/`.
- `lib/routing/`: opens the screens and creates their view models.
- `lib/l10n/`: texts of the app (ARB files); run `flutter gen-l10n` after changing them.
- `test/`: mirrors `lib/`.

## License

Copyright (C) 2026 zenticlabs

The source code is licensed under the [GNU Affero General Public License v3.0 only](LICENSE) (`AGPL-3.0-only`): modified versions
that are distributed, or offered over a network, must make their source available under the same license.

The AniX name, icons and the Suri artwork are **all rights reserved** and not covered by it; forks must replace them.
See [ASSETS-LICENSE.md](ASSETS-LICENSE.md), which also lists third-party material.
