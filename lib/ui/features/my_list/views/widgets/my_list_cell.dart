import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/cover_foot.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_follow.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_look.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_undo_pill.dart';
import 'package:flutter/material.dart';

/// A title in the grid of the list: its cover, one fact on its foot
/// and its name. "Undo" takes the place of the name while it lasts.
class MyListCell extends StatelessWidget {
  const MyListCell({
    super.key,
    required this.cover,
    required this.fact,
    required this.name,
    this.foot,
    this.isCoverGone = false,
    this.isNameGone = false,
    this.onUndo,
  });

  /// It fills the place of the cover.
  final Widget cover;
  final Widget fact;
  final String name;

  /// What the foot of the cover does; its drawing is at the right.
  final Widget? foot;

  /// The cover is on its way to another list.
  final bool isCoverGone;
  final bool isNameGone;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      AspectRatio(
        aspectRatio: 1 / MyListGridLook.heightOf(1),
        child: Visibility.maintain(
          visible: !isCoverGone,
          child: MyListFollow.cover(
            child: Stack(
              fit: StackFit.expand,
              children: [
                cover,
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: CoverFoot(
                      radius: MyListGridLook.radius,
                      child: Padding(
                        padding: EdgeInsets.only(right: foot == null ? 0 : 22),
                        child: fact,
                      ),
                    ),
                  ),
                ),
                if (foot case final foot?)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: MyListGridLook.foot,
                    child: foot,
                  ),
              ],
            ),
          ),
        ),
      ),
      _name(context),
    ],
  );

  Widget _name(BuildContext context) {
    final onUndo = this.onUndo;
    final lines =
        MediaQuery.textScalerOf(
          context,
        ).scale(MyListGridLook.nameStyle.fontSize!) *
        MyListGridLook.nameStyle.height! *
        2;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onUndo,
      excludeFromSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: lines),
          child: Stack(
            children: [
              AnimatedOpacity(
                opacity: isNameGone || onUndo != null ? 0 : 1,
                duration: AppMotion.of(
                  context,
                  const Duration(milliseconds: 150),
                ),
                child: Text(
                  name,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: MyListGridLook.nameStyle.copyWith(
                    color: HorizonColors.text,
                  ),
                ),
              ),
              if (onUndo != null)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MyListUndoPill(onUndo, isBare: true),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
