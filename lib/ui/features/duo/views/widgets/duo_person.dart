import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// Small ringed avatar and name: whose [color] is whose on the Compare charts.
class DuoPerson extends StatelessWidget {
  const DuoPerson({
    super.key,
    required this.name,
    required this.avatarUrl,
    required this.color,
    this.trailing = false,
  });

  final String name;
  final String? avatarUrl;
  final Color color;

  /// Puts the avatar after the name.
  final bool trailing;

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: ClipOval(
        child: MediaCover(
          imageUrl: avatarUrl,
          width: 20,
          height: 20,
          borderRadius: 10,
        ),
      ),
    );
    final label = Flexible(
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppTheme.textPrimary,
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: trailing
          ? [label, const SizedBox(width: 8), avatar]
          : [avatar, const SizedBox(width: 8), label],
    );
  }
}
