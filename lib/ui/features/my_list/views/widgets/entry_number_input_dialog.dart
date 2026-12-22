import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Dialog to type a number (progress, volumes, score); pops the value.
class EntryNumberInputDialog extends StatefulWidget {
  const EntryNumberInputDialog({
    super.key,
    required this.title,
    required this.initialValue,
    required this.max,
    this.decimal = false,
  });

  final String title;
  final num initialValue;
  final num max;

  /// Accept one decimal place (POINT_10_DECIMAL scores).
  final bool decimal;

  @override
  State<EntryNumberInputDialog> createState() => _EntryNumberInputDialogState();
}

class _EntryNumberInputDialogState extends State<EntryNumberInputDialog> {
  late final TextEditingController _controller;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.decimal
          ? widget.initialValue.toStringAsFixed(1)
          : '${widget.initialValue.round()}',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final raw = _controller.text.trim();
    if (raw.isEmpty) {
      setState(() => _validationError = context.l10n.enterValue);
      return;
    }
    final parsed = num.tryParse(raw.replaceAll(',', '.'));
    if (parsed == null || parsed < 0) {
      setState(() => _validationError = context.l10n.invalidNumber);
      return;
    }
    if (parsed > widget.max) {
      setState(
        () => _validationError = context.l10n.maxAllowed(widget.max.round()),
      );
      return;
    }
    Navigator.of(
      context,
    ).pop(widget.decimal ? (parsed * 10).round() / 10 : parsed.round());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.numberWithOptions(decimal: widget.decimal),
        inputFormatters: [
          widget.decimal
              ? FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
              : FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: InputDecoration(
          hintText: context.l10n.zeroToMax(widget.max.round()),
          errorText: _validationError,
        ),
        onChanged: (_) {
          if (_validationError != null) {
            setState(() => _validationError = null);
          }
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(context.l10n.set)),
      ],
    );
  }
}
