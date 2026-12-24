import 'package:anix/data/repositories/credit_repository.dart';
import 'package:anix/domain/models/anilist_page.dart';
import 'package:anix/domain/models/media_credits.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';

/// Every character of a title, page by page, voiced in one language.
class MediaCharactersViewModel extends PagedViewModel<MediaCharacter> {
  MediaCharactersViewModel({
    required this._repository,
    required this._mediaId,
    this._voiceLanguage,
  });

  final CreditRepository _repository;
  final int _mediaId;

  String? _voiceLanguage;
  String? get voiceLanguage => _voiceLanguage ?? voiceLanguages.firstOrNull;

  List<String> get voiceLanguages => MediaCharacter.voiceLanguages(items);

  void pickVoiceLanguage(String language) {
    _voiceLanguage = language;
    notifyListeners();
  }

  @override
  Future<AniListPage<MediaCharacter>> fetchPage(
    int page, {
    required bool forceRefresh,
    required bool optional,
  }) => _repository.getMediaCharacters(
    _mediaId,
    page: page,
    forceRefresh: forceRefresh,
    optional: optional,
  );

  @override
  int idOf(MediaCharacter item) => item.id;
}
