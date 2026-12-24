import 'dart:async';

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/utils/continue_on_site.dart';
import 'package:flutter/material.dart';

/// Blocks or unblocks someone on AniList's site: its API only tells who is
/// blocked. [onReturn] runs when the user comes back, to read the new state.
class BlockUserButton extends StatefulWidget {
  const BlockUserButton({
    super.key,
    required this.name,
    required this.siteUrl,
    required this.isBlocked,
    required this.onReturn,
  });

  final String name;
  final String siteUrl;
  final bool isBlocked;
  final VoidCallback onReturn;

  @override
  State<BlockUserButton> createState() => _BlockUserButtonState();
}

class _BlockUserButtonState extends State<BlockUserButton> {
  bool _onSite = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (!_onSite) return;
        _onSite = false;
        widget.onReturn();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _openSite() async {
    final l10n = context.l10n;
    final opened = await continueOnSite(
      context,
      title: widget.isBlocked
          ? l10n.unblockUserQuestion(widget.name)
          : l10n.blockUserQuestion(widget.name),
      explanation: l10n.blockOnSiteExplanation,
      url: widget.siteUrl,
    );
    if (opened) _onSite = true;
  }

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: () => unawaited(_openSite()),
    icon: const Icon(AppIcons.block, size: 20),
    tooltip: widget.isBlocked
        ? context.l10n.unblockUser
        : context.l10n.blockUser,
  );
}
