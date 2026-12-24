import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The space between the page's content and the screen's edges.
const double mediaDetailInset = 18;

class MediaDetailSectionTitle extends StatelessWidget {
  const MediaDetailSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTheme.subSectionTitleStyle);
  }
}
