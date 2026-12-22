import 'package:flutter/foundation.dart';

/// Mixin that prevents calling [notifyListeners] after [dispose].
mixin SafeChangeNotifier on ChangeNotifier {
  bool _isDisposed = false;
  bool get isDisposed => _isDisposed;

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
