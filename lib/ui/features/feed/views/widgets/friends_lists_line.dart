import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:flutter/material.dart';

/// A line of the friends' lists: a round [leading] and what it is.
class FriendsListsLine extends StatelessWidget {
  const FriendsListsLine({
    super.key,
    required this.leading,
    required this.title,
    this.line,
    this.color = HorizonColors.text,
    this.titleLines = 1,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String? line;
  final Color color;
  final int titleLines;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: titleLines,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                      if (line case final line?) ...[
                        const SizedBox(height: 2),
                        Text(
                          line,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: HorizonColors.textSoft,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
