import 'dart:math' as math;

import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:flutter/material.dart';

/// The measures of a title in each layout of the list.
extension MyListLook on ListViewMode {
  Size get rowCover =>
      this == ListViewMode.compact ? const Size(47, 66) : MyListRow.cover;

  double get rowCoverRadius =>
      this == ListViewMode.compact ? 9 : MyListRow.coverRadius;

  /// Under each row.
  double get rowGap => this == ListViewMode.compact ? 16 : 22;

  double get rowNameSize => this == ListViewMode.compact ? 15.5 : 16.5;

  /// Of a title under its series.
  Size get partCover =>
      this == ListViewMode.compact ? const Size(37, 52) : const Size(46, 64);

  double get partGap => this == ListViewMode.compact ? 12 : 14;
}

/// The measures of the covers of the grid.
abstract final class MyListGridLook {
  static const double margin = 20;
  static const double between = 12;
  static const double under = 20;
  static const double radius = 12;

  /// Of the foot that is the title's button.
  static const double foot = 44;
  static const double _height = 150 / 106.67;
  static const TextStyle nameStyle = TextStyle(
    fontSize: 13,
    height: 1.22,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.25,
  );

  /// Three on a phone, and more where they would be too large.
  static int columnsOf(double width) =>
      math.max(3, (width - 2 * margin + between) ~/ 140);

  static double widthOf(double width) {
    final columns = columnsOf(width);
    return (width - 2 * margin - between * (columns - 1)) / columns;
  }

  static double heightOf(double coverWidth) => coverWidth * _height;
}
