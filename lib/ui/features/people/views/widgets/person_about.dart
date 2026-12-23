import 'package:anix/domain/utils/review_text.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_block_view.dart';
import 'package:flutter/material.dart';

/// Who a character or a person is: the start of the text, the rest when asked for.
/// Spoilers stay covered until tapped.
class PersonAbout extends StatefulWidget {
  const PersonAbout({super.key, required this.blocks, required this.onOpenUrl});

  final List<ReviewBlock> blocks;
  final ValueChanged<String> onOpenUrl;

  @override
  State<PersonAbout> createState() => _PersonAboutState();
}

class _PersonAboutState extends State<PersonAbout> {
  static const int _shownAtFirst = 2;

  final Set<int> _revealed = {};
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final blocks = widget.blocks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final block in _isExpanded ? blocks : blocks.take(_shownAtFirst))
          ReviewBlockView(
            block: block,
            fontSize: 14,
            revealed: _revealed,
            onReveal: (spoiler) => setState(() => _revealed.add(spoiler)),
            onOpenUrl: widget.onOpenUrl,
          ),
        if (blocks.length > _shownAtFirst)
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(44, 44),
            ),
            onPressed: () => setState(() => _isExpanded = !_isExpanded),
            child: Text(
              _isExpanded ? context.l10n.seeLess : context.l10n.readMore,
            ),
          ),
      ],
    );
  }
}
