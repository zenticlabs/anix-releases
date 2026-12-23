import 'package:anix/data/repositories/share_card_repository.dart';
import 'package:anix/domain/models/share_card_kind.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/models/year_card_style.dart';
import 'package:anix/domain/utils/year_recap.dart';
import 'package:anix/ui/core/utils/share_card_view_model.dart';

/// The picture that shares the viewer's year.
class YearCardViewModel extends ShareCardViewModel<YearCardStyle> {
  YearCardViewModel({
    required super.repository,
    required this.recap,
    required this.profile,
  }) : _repository = repository,
       super(kind: ShareCardKind.year, styles: YearCardStyle.values);

  final ShareCardRepository _repository;
  final YearRecap recap;
  final UserProfile profile;

  bool _showsSuri = false;

  /// Whether Suri is on the looks that can have her ([YearCardStyle.hasSuri]).
  bool get showsSuri => _showsSuri;

  @override
  Future<void> load() async {
    try {
      _showsSuri = await _repository.loadShowsSuri();
    } catch (_) {
      // Just a preference: she stays out.
    }
    await super.load();
  }

  void setShowsSuri(bool isShown) {
    if (_showsSuri == isShown) return;
    _showsSuri = isShown;
    notifyListeners();
    _repository.saveShowsSuri(isShown).ignore();
  }
}
