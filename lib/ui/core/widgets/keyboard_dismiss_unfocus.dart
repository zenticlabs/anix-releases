import 'package:flutter/material.dart';

/// Takes the focus off the focused text field when the keyboard closes (back
/// gesture, keyboard's hide key), so the field doesn't stay focused with no
/// keyboard. Sits once above every route (`MaterialApp.builder`).
class KeyboardDismissUnfocus extends StatefulWidget {
  const KeyboardDismissUnfocus({super.key, required this.child});

  final Widget child;

  @override
  State<KeyboardDismissUnfocus> createState() => _KeyboardDismissUnfocusState();
}

class _KeyboardDismissUnfocusState extends State<KeyboardDismissUnfocus>
    with WidgetsBindingObserver {
  double _lastInset = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (!mounted) return;
    final inset = View.of(context).viewInsets.bottom;
    final closed = _lastInset > 0 && inset == 0;
    _lastInset = inset;
    if (!closed) return;
    final focus = FocusManager.instance.primaryFocus;
    final editing =
        focus?.context?.findAncestorWidgetOfExactType<EditableText>() != null;
    if (editing) focus!.unfocus();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
