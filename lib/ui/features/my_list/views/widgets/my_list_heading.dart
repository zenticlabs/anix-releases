import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:flutter/material.dart';

/// What the titles under it have in common.
class MyListHeading extends StatelessWidget {
  const MyListHeading(this.text, {super.key, required this.isFirst});

  final String text;
  final bool isFirst;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20, isFirst ? 8 : 12, 20, 14),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13.5,
          height: 1.35,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.25,
          color: HorizonColors.textSoft,
        ),
      ),
    ),
  );
}
