import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_option_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Why something is refused; its author reads the [note], when there is one.
typedef AniXRefusalChoice = ({AniXRefusal refusal, String note});

/// Asks why; null when given up.
Future<AniXRefusalChoice?> showAniXRefuse(BuildContext context) =>
    showModalBottomSheet<AniXRefusalChoice>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _RefuseSheet(),
    );

class _RefuseSheet extends StatefulWidget {
  const _RefuseSheet();

  @override
  State<_RefuseSheet> createState() => _RefuseSheetState();
}

class _RefuseSheetState extends State<_RefuseSheet> {
  /// The longest the server takes.
  static const int _noteLimit = 500;

  final _note = TextEditingController();
  AniXRefusal _refusal = AniXRefusal.offTopic;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _writes => _refusal == AniXRefusal.other;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetDragHandle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 14, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.aniXRefuseTitle,
                      style: AppTheme.sectionTitleStyle,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.aniXRefuseExplanation,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              for (final refusal in AniXRefusal.values)
                AniXOptionRow(
                  label: refusal.label(l10n),
                  hint: refusal == AniXRefusal.other
                      ? l10n.aniXRefuseWrite
                      : '',
                  isSelected: refusal == _refusal,
                  onTap: () => setState(() => _refusal = refusal),
                ),
              if (_writes)
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
                  child: TextField(
                    controller: _note,
                    autofocus: true,
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(_noteLimit),
                    ],
                    decoration: InputDecoration(hintText: l10n.aniXRefuseHint),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 12, 6, 0),
                child: ValueListenableBuilder(
                  valueListenable: _note,
                  builder: (context, value, _) {
                    final note = value.text.trim();
                    return FilledButton(
                      onPressed: _writes && note.isEmpty
                          ? null
                          : () => Navigator.of(context).pop((
                              refusal: _refusal,
                              note: _writes ? note : '',
                            )),
                      child: Text(l10n.aniXRefuse),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
