import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_thread_row.dart';
import 'package:flutter/material.dart';

/// A discussion in a card of its own, among other sections of a page.
class ForumThreadCard extends StatelessWidget {
  const ForumThreadCard({super.key, required this.thread, required this.onTap});

  final ForumThread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: AppTheme.coverCardDecoration(),
    child: Material(
      type: MaterialType.transparency,
      child: ForumThreadRow(thread: thread, onTap: onTap, sideInset: 14),
    ),
  );
}
