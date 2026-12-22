import 'package:flutter/material.dart';

/// Creates a screen's ViewModel once, when its route is first built, and
/// disposes it when the route is popped. It does not listen to it: the screen
/// does, so ViewModels may notify while the screen is still building.
class RouteViewModel<VM extends ChangeNotifier> extends StatefulWidget {
  const RouteViewModel({
    super.key,
    required this.create,
    required this.builder,
  });

  final VM Function(BuildContext context) create;
  final Widget Function(BuildContext context, VM viewModel) builder;

  @override
  State<RouteViewModel<VM>> createState() => _RouteViewModelState<VM>();
}

class _RouteViewModelState<VM extends ChangeNotifier>
    extends State<RouteViewModel<VM>> {
  late final VM _viewModel = widget.create(context);

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _viewModel);
}
