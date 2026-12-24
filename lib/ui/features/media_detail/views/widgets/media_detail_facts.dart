import 'package:anix/ui/core/l10n/media_info_labels.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/pill_rows.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_section_header.dart';
import 'package:flutter/material.dart';

/// The title's plain facts, straight on the page: what each is and, in line
/// beside it, its value.
class MediaDetailFacts extends StatelessWidget {
  const MediaDetailFacts({super.key, required this.title, required this.facts});

  final String title;
  final List<MediaFact> facts;

  static const TextStyle _labelStyle = TextStyle(
    fontSize: 13.5,
    height: 1.4,
    color: AppTheme.textSecondary,
  );

  @override
  Widget build(BuildContext context) {
    final labelWidth = [
      for (final fact in facts)
        spanWidth(context, TextSpan(text: fact.label, style: _labelStyle)),
    ].reduce((a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MediaDetailSectionHeader(title: title),
        for (final (index, fact) in facts.indexed)
          Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : 9),
            child: MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: labelWidth,
                    child: Text(fact.label, style: _labelStyle),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Text(
                      fact.value,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
