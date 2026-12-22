import 'package:anix/data/repositories/share_card_repository.dart';
import 'package:anix/domain/models/share_card_kind.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:flutter/foundation.dart';

/// A picture to share that comes in several looks: which one, and sending it.
class ShareCardViewModel<S extends Enum> extends ChangeNotifier
    with SafeChangeNotifier {
  ShareCardViewModel({
    required this._repository,
    required this._kind,
    required this.styles,
  });

  final ShareCardRepository _repository;
  final ShareCardKind _kind;

  /// The looks, in order.
  final List<S> styles;

  S? _style;

  /// Null until the look last picked is read, so the preview opens on it.
  S? get style => _style;

  bool _isSharing = false;
  bool get isSharing => _isSharing;

  Future<void> load() async {
    S? saved;
    try {
      final name = await _repository.loadStyle(_kind);
      saved = styles.where((style) => style.name == name).firstOrNull;
    } catch (_) {
      // Just a preference: open on the first look.
    }
    _style ??= saved ?? styles.first;
    notifyListeners();
  }

  void selectStyle(S style) {
    if (_style == style) return;
    _style = style;
    notifyListeners();
    _repository.saveStyle(_kind, style.name).ignore();
  }

  /// Sends what [render] draws; false when it could not be drawn or sent.
  Future<bool> share(Future<Uint8List> Function() render) async {
    if (_isSharing) return true;
    _isSharing = true;
    notifyListeners();
    try {
      await _repository.share(_kind, await render());
      return true;
    } catch (error, stack) {
      debugPrint('Sharing the ${_kind.name} card failed: $error\n$stack');
      return false;
    } finally {
      _isSharing = false;
      notifyListeners();
    }
  }
}
