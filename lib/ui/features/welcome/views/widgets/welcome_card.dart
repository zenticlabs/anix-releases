import 'dart:async';

import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/app_switch_tile.dart';
import 'package:anix/ui/core/widgets/delayed_entrance.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_key.dart';
import 'package:anix/ui/features/welcome/view_models/welcome_view_model.dart';
import 'package:anix/ui/features/welcome/views/widgets/welcome_title_count.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// What [step] asks, its choice and the buttons, near the thumb.
class WelcomeCard extends StatelessWidget {
  const WelcomeCard({
    super.key,
    required this.step,
    required this.viewModel,
    required this.onImport,
    required this.onAlerts,
  });

  /// Also once the card is on its way out, when the ViewModel has none.
  final WelcomeStep step;
  final WelcomeViewModel viewModel;

  /// Brings a list from MyAnimeList.
  final VoidCallback onImport;
  final VoidCallback onAlerts;

  static const _message = TextStyle(
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    color: HorizonColors.textSoft,
  );
  static const double _buttonHeight = 54;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = viewModel.userName;
    final choice = _choice(context);
    return Material(
      color: HorizonColors.control,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: AnimatedSize(
        duration: AppMotion.of(context, const Duration(milliseconds: 260)),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _top(context),
              DelayedEntrance(
                key: ValueKey(step),
                delay: const Duration(milliseconds: 60),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                builder: (context, t, child) => Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, 14 * (1 - t)),
                    child: child,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      switch (step) {
                        WelcomeStep.list => l10n.welcomeHi(name),
                        WelcomeStep.greeting => l10n.welcomeNew(name),
                        WelcomeStep.navBar => l10n.welcomeBar,
                        WelcomeStep.alerts => l10n.welcomeAlerts,
                      },
                      style: const TextStyle(
                        fontSize: 25,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.7,
                        color: HorizonColors.text,
                      ),
                    ),
                    const SizedBox(height: 5),
                    switch (step) {
                      WelcomeStep.list => WelcomeTitleCount(
                        viewModel.titleCount,
                        style: _message,
                      ),
                      WelcomeStep.greeting => Text(
                        l10n.welcomeNewMessage,
                        style: _message,
                      ),
                      WelcomeStep.navBar => Text(
                        l10n.welcomeBarMessage,
                        style: _message,
                      ),
                      WelcomeStep.alerts => Text(
                        l10n.welcomeAlertsMessage,
                        style: _message,
                      ),
                    },
                    const SizedBox(height: 14),
                    ?choice,
                    if (choice != null) const SizedBox(height: 14),
                  ],
                ),
              ),
              _buttons(context),
            ],
          ),
        ),
      ),
    );
  }

  /// How far it is, and the way out of it all. The last step has its own.
  Widget _top(BuildContext context) {
    final count = viewModel.stepCount;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: AnimatedContainer(
                duration: AppMotion.of(context, AppMotion.pill),
                width: 30,
                height: 4,
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  color: i <= viewModel.stepIndex
                      ? HorizonColors.accent
                      : HorizonColors.controlSelected,
                ),
              ),
            ),
          const Spacer(),
          if (viewModel.stepIndex < count - 1)
            _QuietButton(
              label: context.l10n.welcomeSkip,
              onTap: viewModel.finish,
            ),
        ],
      ),
    );
  }

  Widget? _choice(BuildContext context) {
    final l10n = context.l10n;
    MyListKey key<T>(
      List<T> values,
      T picked,
      String Function(T) label,
      ValueChanged<T> onPick,
      String about,
    ) => MyListKey(
      semanticsLabel: about,
      isWide: true,
      background: HorizonColors.controlOn,
      sides: [
        for (final value in values)
          (label: label(value), color: HorizonColors.text, icon: null),
      ],
      picked: values.indexOf(picked),
      onPick: (i) => onPick(values[i]),
    );
    return switch (step) {
      WelcomeStep.greeting => null,
      WelcomeStep.list => key(
        ListViewMode.values,
        viewModel.layout,
        (mode) => mode.label(l10n),
        viewModel.pickLayout,
        l10n.viewModeSection,
      ),
      WelcomeStep.navBar => key(
        AppNavStyle.values,
        viewModel.navStyle,
        (style) => style.label(l10n),
        viewModel.pickNavStyle,
        l10n.navStyleHeader,
      ),
      WelcomeStep.alerts => Column(
        children: [
          for (final alert in WelcomeAlert.values) ...[
            if (alert.index > 0)
              const Divider(
                height: 1,
                thickness: 1,
                color: HorizonColors.controlSelected,
              ),
            AppSwitchTile(
              title: switch (alert) {
                WelcomeAlert.episodes => l10n.welcomeAlertsEpisodes,
                WelcomeAlert.seasons => l10n.welcomeAlertsSeasons,
                WelcomeAlert.social => l10n.welcomeAlertsSocial,
              },
              titleStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: HorizonColors.text,
              ),
              // The switch has room of its own around it.
              padding: EdgeInsets.zero,
              value: viewModel.isOn(alert),
              onChanged: (_) {
                unawaited(HapticFeedback.selectionClick());
                viewModel.toggleAlert(alert);
              },
            ),
          ],
        ],
      ),
    };
  }

  Widget _buttons(BuildContext context) {
    final l10n = context.l10n;
    final isAlerts = step == WelcomeStep.alerts;
    final hasNo = isAlerts && viewModel.wantsAlerts;
    final main = _MainButton(
      label: switch (step) {
        WelcomeStep.list || WelcomeStep.navBar => l10n.welcomeKeep,
        WelcomeStep.greeting => l10n.welcomeGotIt,
        WelcomeStep.alerts =>
          hasNo ? l10n.welcomeAlertsOn : l10n.welcomeAlertsNone,
      },
      onTap: isAlerts ? onAlerts : viewModel.next,
    );
    return LayoutBuilder(
      builder: (context, box) => Row(
        spacing: 14,
        children: [
          // As wide as its words, and the main one takes the rest.
          if (step == WelcomeStep.greeting)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * 0.5),
              child: _QuietButton(
                label: l10n.welcomeFromMal,
                icon: AppIcons.chevronRight,
                height: _buttonHeight,
                onTap: onImport,
              ),
            ),
          if (hasNo)
            Expanded(
              flex: 3,
              child: _QuietButton(
                label: l10n.welcomeAlertsNotNow,
                height: _buttonHeight,
                onTap: viewModel.declineAlerts,
              ),
            ),
          Expanded(flex: 5, child: main),
        ],
      ),
    );
  }
}

class _MainButton extends StatelessWidget {
  const _MainButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: () {
      unawaited(HapticFeedback.lightImpact());
      onTap();
    },
    style: FilledButton.styleFrom(
      backgroundColor: HorizonColors.accent,
      foregroundColor: HorizonColors.page,
      minimumSize: const Size.fromHeight(WelcomeCard._buttonHeight),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      shape: const StadiumBorder(),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 17,
          letterSpacing: 0,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

/// Only words: never a match for the main one.
class _QuietButton extends StatelessWidget {
  const _QuietButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.height = 44,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: height,
        child: Center(
          widthFactor: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w600,
                    color: HorizonColors.textSoft,
                  ),
                ),
                if (icon case final icon?) ...[
                  const SizedBox(width: 4),
                  Icon(icon, size: 16, color: HorizonColors.textSoft),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
