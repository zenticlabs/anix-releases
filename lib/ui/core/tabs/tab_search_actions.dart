import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/header_capsule.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/header_icon_button.dart';
import 'package:flutter/material.dart';

/// The search as a button of a tab's header, beside the tab's own; while the
/// search is open, the same button closes it.
/// A tap on it doesn't count as one outside the field ([TextFieldTapRegion]),
/// which would run the search it is about to close.
class TabSearchActions extends StatelessWidget {
  const TabSearchActions({
    super.key,
    this.leading,
    this.trailing,
    required this.isOpen,
    required this.tooltip,
    this.hasFilters = false,
    required this.onOpen,
    required this.onClose,
  });

  final Widget? leading;
  final Widget? trailing;
  final bool isOpen;
  final String tooltip;

  /// Marks the closed search when filters are set behind it.
  final bool hasFilters;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final search = TextFieldTapRegion(
      child: HeaderIconButton(
        icon: Icon(isOpen ? AppIcons.close : AppIcons.search),
        tooltip: isOpen ? context.l10n.close : tooltip,
        showDot: hasFilters && !isOpen,
        onPressed: isOpen ? onClose : onOpen,
      ),
    );
    if (leading == null && trailing == null) return search;
    return HeaderCapsule(children: [?leading, search, ?trailing]);
  }
}
