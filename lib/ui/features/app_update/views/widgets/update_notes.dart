import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// What changed: a line right above a list is its heading, "• " lines are
/// items, anything else is plain text.
class UpdateNotes extends StatelessWidget {
  const UpdateNotes({super.key, required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    final lines = [
      for (final line in notes.split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ];
    const style = TextStyle(
      fontSize: 14,
      color: AppTheme.textReading,
      height: 1.4,
    );
    bool item(int i) => i < lines.length && lines[i].startsWith('• ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines.length; i++)
          if (item(i))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(width: 16, child: Text('•', style: style)),
                  Expanded(child: Text(lines[i].substring(2), style: style)),
                ],
              ),
            )
          else if (item(i + 1))
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 18),
              child: Semantics(
                header: true,
                child: Text(lines[i], style: AppTheme.subSectionTitleStyle),
              ),
            )
          else
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
              child: Text(lines[i], style: style),
            ),
      ],
    );
  }
}
