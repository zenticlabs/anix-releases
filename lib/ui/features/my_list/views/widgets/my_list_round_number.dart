import 'package:anix/domain/models/list_moment.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// A large number that fills up as the viewer gets to it, and turns amber
/// there.
class MyListRoundNumber extends StatelessWidget {
  const MyListRoundNumber(this.moment, {super.key});

  final RoundNumberMoment moment;

  /// It fills over the last units before it.
  static const _span = 20;

  static const _mark = '\u0000';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final RoundNumberMoment(:goal, :left, :isReached) = moment;
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    ).format(goal);
    final [before, after] = isReached
        ? [l10n.momentReached, '']
        : (moment.type == MediaType.manga
                  ? l10n.momentChaptersToGo(left, _mark)
                  : l10n.momentToGo(left, _mark))
              .split(_mark);
    return Semantics(
      label: '$number. $before${isReached ? '' : left}$after',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: 1 - left / _span),
                duration: AppMotion.of(context, AppMotion.section),
                curve: Curves.easeOutCubic,
                builder: (context, filled, _) => _number(number, filled),
              ),
              const SizedBox(width: 12),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: before, style: isReached ? _strong : null),
                    if (!isReached) TextSpan(text: '$left', style: _strong),
                    TextSpan(text: after),
                  ],
                ),
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0,
                  color: HorizonColors.textSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _strong = TextStyle(
    fontWeight: FontWeight.w600,
    color: HorizonColors.text,
  );

  Widget _number(String number, double filled) {
    Text at(Color color) => Text(
      number,
      maxLines: 1,
      style: TextStyle(
        fontSize: 34,
        height: 1.2,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.3,
        color: color,
      ),
    );
    return Stack(
      children: [
        at(HorizonColors.controlSelected),
        ClipRect(
          clipper: _Filled(filled),
          child: at(
            moment.isReached ? HorizonColors.finish : HorizonColors.text,
          ),
        ),
      ],
    );
  }
}

class _Filled extends CustomClipper<Rect> {
  const _Filled(this.part);

  final double part;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * part.clamp(0, 1), size.height);

  @override
  bool shouldReclip(_Filled oldClipper) => oldClipper.part != part;
}
