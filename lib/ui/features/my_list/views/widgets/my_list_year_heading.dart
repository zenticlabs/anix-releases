import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_heading.dart';
import 'package:flutter/material.dart';

/// The year over the titles finished in it; null for those without a date.
class MyListYearHeading extends StatelessWidget {
  const MyListYearHeading(this.year, {super.key, required this.isFirst});

  final int? year;
  final bool isFirst;

  @override
  Widget build(BuildContext context) => MyListHeading(
    year == null ? context.l10n.noFinishDate : '$year',
    isFirst: isFirst,
  );
}
