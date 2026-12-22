import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:flutter/foundation.dart';

/// Trending covers for the onboarding background wall.
class OnboardingViewModel extends ChangeNotifier with SafeChangeNotifier {
  OnboardingViewModel({required this._mediaRepository});

  final MediaRepository _mediaRepository;

  List<String> _coverUrls = const [];

  /// Empty until loaded (or offline): the wall then shows colored tiles.
  List<String> get coverUrls => _coverUrls;

  Future<void> loadCovers() async {
    try {
      final result = await _mediaRepository.discoverMedia(
        perPage: 36,
        sort: const ['TRENDING_DESC'],
      );
      final urls = result.items
          .map((m) => m.coverLarge ?? m.coverExtraLarge)
          .whereType<String>()
          .where((u) => u.isNotEmpty)
          .toList();
      if (urls.isEmpty) return;
      _coverUrls = urls;
      notifyListeners();
    } catch (_) {
      // No covers: the wall keeps its colored tiles.
    }
  }
}
