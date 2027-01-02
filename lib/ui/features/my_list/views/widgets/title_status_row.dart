import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_status_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The lists a title can be in, in one row; the one it is in is white, as the
/// open tab of the list.
class TitleStatusRow extends StatefulWidget {
  const TitleStatusRow({
    super.key,
    required this.status,
    required this.type,
    required this.onChanged,
  });

  final MediaListStatus status;
  final MediaType type;
  final ValueChanged<MediaListStatus> onChanged;

  @override
  State<TitleStatusRow> createState() => _TitleStatusRowState();
}

class _TitleStatusRowState extends State<TitleStatusRow> {
  final _picked = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(Duration.zero));
  }

  @override
  void didUpdateWidget(TitleStatusRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status == widget.status) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(AppMotion.slide));
  }

  /// The one it is in comes to the middle, with the next ones on its sides.
  void _show(Duration time) {
    final picked = _picked.currentContext;
    if (!mounted || picked == null) return;
    unawaited(
      Scrollable.ensureVisible(
        picked,
        alignment: 0.5,
        duration: AppMotion.of(context, time),
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: math.max(44, MediaQuery.textScalerOf(context).scale(14) * 1.3 + 20),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final status in EntryStatusField.order) _pill(context, status),
        ],
      ),
    ),
  );

  Widget _pill(BuildContext context, MediaListStatus status) {
    final isPicked = status == widget.status;
    return Semantics(
      key: isPicked ? _picked : null,
      button: true,
      selected: isPicked,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (isPicked) return;
          unawaited(HapticFeedback.selectionClick());
          widget.onChanged(status);
        },
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.pill),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: ShapeDecoration(
            color: isPicked ? HorizonColors.text : HorizonColors.control,
            shape: const StadiumBorder(),
          ),
          child: Text(
            status.labelFor(context.l10n, widget.type),
            maxLines: 1,
            style: TextStyle(
              fontSize: 14,
              height: 1.3,
              fontWeight: isPicked ? FontWeight.w700 : FontWeight.w600,
              color: isPicked ? HorizonColors.page : HorizonColors.textSoft,
            ),
          ),
        ),
      ),
    );
  }
}
