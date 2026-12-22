import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:flutter/foundation.dart';

/// Loads the full details of a favourite character.
class CharacterDetailViewModel extends ChangeNotifier with SafeChangeNotifier {
  CharacterDetailViewModel({
    required this._userRepository,
    required this.characterId,
  });

  final UserRepository _userRepository;
  final int characterId;

  CharacterDetail? _detail;
  bool _isLoading = true;
  Object? _error;

  CharacterDetail? get detail => _detail;
  bool get isLoading => _isLoading;
  Object? get error => _error;

  Future<void> load() async {
    if (_error != null) {
      _error = null;
      _isLoading = true;
      notifyListeners();
    }
    try {
      _detail = await _userRepository.getCharacterDetail(characterId);
    } catch (e) {
      _error = e;
    }
    _isLoading = false;
    notifyListeners();
  }
}
