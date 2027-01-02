import 'package:flutter/foundation.dart';

/// What [_read] takes from [_source], told only when it changes: a page that
/// uses little of a ViewModel isn't rebuilt by everything else it tells.
class SelectedValue<T> extends ValueNotifier<T> {
  SelectedValue(this._source, this._read) : super(_read()) {
    _source.addListener(_update);
  }

  final Listenable _source;
  final T Function() _read;

  void _update() => value = _read();

  @override
  void dispose() {
    _source.removeListener(_update);
    super.dispose();
  }
}
