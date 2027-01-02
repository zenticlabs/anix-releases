import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A rounded tab: white when [active], the flat surface otherwise. Rows of
/// them, blending from one look to the other, switch the profile tabs, the media type and the comparison lists.
class PillTab extends StatelessWidget {
  const PillTab({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    this.minHeight = 44,
    this.leading,
    this.trailing,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final double minHeight;

  /// Round, against the pill's left end, such as a face.
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: active ? 1 : 0),
      duration: AppMotion.of(context, AppMotion.pill),
      builder: (context, t, _) => _pill(t),
    );
  }

  /// The tab at [t] of the way to active.
  Widget _pill(double t) {
    return Semantics(
      selected: active,
      button: true,
      child: Material(
        color: Color.lerp(
          AppTheme.surfaceElevated.withValues(alpha: 0),
          AppTheme.textPrimary,
          t,
        ),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: EdgeInsets.fromLTRB(leading == null ? 16 : 6, 0, 16, 0),
              child: Center(widthFactor: 1, child: _content(t)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(double t) {
    final text = Text(
      label,
      maxLines: 1,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.lerp(FontWeight.w600, FontWeight.w800, t),
        color: Color.lerp(AppTheme.textSecondary, AppTheme.amoledBlack, t),
      ),
    );
    if (leading == null && trailing == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [?leading, text, ?trailing],
    );
  }
}
