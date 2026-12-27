import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:flutter/material.dart';

/// Where AniX's answer goes while there is none: what is happening with the
/// thread, and [child] below it.
class AniXNoticeBlock extends StatelessWidget {
  const AniXNoticeBlock({
    super.key,
    required this.title,
    this.message = '',
    this.child,
  });

  final String title;
  final String message;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SolidBlock(
    padding: const EdgeInsets.all(15),
    radius: 18,
    child: SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          if (message.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
          if (child case final child?) ...[const SizedBox(height: 14), child],
        ],
      ),
    ),
  );
}
