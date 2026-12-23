import 'package:anix/domain/models/series_group.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_layer.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_pace.dart';
import 'package:flutter/material.dart';

/// Opens a series' page out of its card on the list: the card grows into the
/// page while its covers leave one after the other for their own places.
/// Without a card ([from] null), or with reduced motion, it just appears.
class SeriesPageRoute extends PageRoute<void> {
  SeriesPageRoute({
    required this.group,
    required this.from,
    required this.animated,
    required SeriesPace pace,
    required this.builder,
  }) : _pace = ValueNotifier(pace);

  final SeriesGroup group;
  final SeriesSpotsState? from;
  final bool animated;
  final WidgetBuilder builder;
  final ValueNotifier<SeriesPace> _pace;

  final _pageKey = GlobalKey<SeriesSpotsState>();
  final _flying = ValueNotifier<Set<Object>>(const {});

  @override
  Duration get transitionDuration =>
      animated ? _pace.value.opening : Duration.zero;

  @override
  Duration get reverseTransitionDuration =>
      animated ? _pace.value.closing : Duration.zero;

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool didPop(void result) {
    // Whoever leaves is done here. Left halfway, it goes back as it came.
    if (controller!.isCompleted) {
      _pace.value = SeriesPace.leaving;
      controller!.reverseDuration = reverseTransitionDuration;
    }
    return super.didPop(result);
  }

  @override
  void dispose() {
    _pace.dispose();
    _flying.dispose();
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => SeriesOpening(
    animation: animation,
    pace: _pace,
    flying: _flying,
    child: SeriesSpots(
      key: _pageKey,
      child: Builder(builder: builder),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => SeriesFlightLayer(
    animation: animation,
    pace: _pace,
    flying: _flying,
    group: group,
    from: from,
    to: _pageKey,
    child: child,
  );
}
