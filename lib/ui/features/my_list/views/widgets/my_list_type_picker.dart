import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:flutter/material.dart';

/// Anime or manga, side by side in a capsule.
class MyListTypePickerBar extends StatelessWidget {
  const MyListTypePickerBar({
    super.key,
    required this.type,
    required this.onType,
    required this.isCentered,
  });

  final MediaType type;
  final ValueChanged<MediaType> onType;

  /// In the middle of the screen, between two capsules it leaves more room
  /// for.
  final bool isCentered;

  /// As tall as the capsule of the buttons, with its edge around the options.
  static const double _capsuleHeight = 40;
  static const double _capsuleEdge = 3;

  static double _capsuleHeightOf(TextScaler scaler) =>
      math.max(_capsuleHeight, scaler.scale(15) * 1.3 + 18);

  /// Its height, room for the finger included; it grows with the text.
  static double heightOf(BuildContext context) =>
      math.max(44, _capsuleHeightOf(MediaQuery.textScalerOf(context)));

  @override
  Widget build(BuildContext context) {
    final alignment = isCentered ? Alignment.center : Alignment.centerLeft;
    final height = heightOf(context);
    return Align(
      alignment: alignment,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: SizedBox(height: height, child: _capsule(context, height)),
      ),
    );
  }

  Widget _capsule(BuildContext context, double height) {
    final capsule = _capsuleHeightOf(MediaQuery.textScalerOf(context));
    // The finger's place is taller than the capsule.
    final spare = (height - capsule) / 2;
    return Stack(
      children: [
        Positioned.fill(
          top: spare,
          bottom: spare,
          child: const DecoratedBox(
            decoration: ShapeDecoration(
              color: HorizonColors.control,
              shape: StadiumBorder(),
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final option in MediaType.values)
              _option(
                option,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    option == MediaType.values.first ? _capsuleEdge : 0,
                    spare + _capsuleEdge,
                    option == MediaType.values.last ? _capsuleEdge : 0,
                    spare + _capsuleEdge,
                  ),
                  child: AnimatedContainer(
                    duration: _colorTime(context),
                    padding: EdgeInsets.symmetric(
                      horizontal: isCentered ? 12 : 16,
                    ),
                    decoration: ShapeDecoration(
                      color: option == type
                          ? HorizonColors.controlSelected
                          : HorizonColors.control,
                      shape: const StadiumBorder(),
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        _label(context, option),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: isCentered ? 14.5 : 15,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0,
                          color: option == type
                              ? HorizonColors.text
                              : HorizonColors.textSoft,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Duration _colorTime(BuildContext context) =>
      AppMotion.of(context, const Duration(milliseconds: 200));

  String _label(BuildContext context, MediaType option) =>
      option == MediaType.anime ? context.l10n.anime : context.l10n.manga;

  Widget _option(MediaType option, {required Widget child}) => Semantics(
    button: true,
    selected: option == type,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onType(option),
      child: child,
    ),
  );
}
