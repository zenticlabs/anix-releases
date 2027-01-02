import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_switch_tile.dart';
import 'package:anix/ui/core/widgets/list_layout_selector.dart';
import 'package:anix/ui/core/widgets/nav_style_selector.dart';
import 'package:anix/ui/core/widgets/score_style_selector.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_section.dart';
import 'package:flutter/material.dart';

/// Settings > Appearance: score style, how My List looks, the bottom bar and
/// cover colours.
class AppearanceSettingsView extends StatelessWidget {
  const AppearanceSettingsView({
    super.key,
    required this.authViewModel,
    required this.myListViewModel,
  });

  final AuthViewModel authViewModel;
  final MyListViewModel myListViewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        title: Text(
          context.l10n.appearance,
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([authViewModel, myListViewModel]),
        builder: (context, _) {
          final session = authViewModel.session;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                SettingsSection(
                  title: context.l10n.scoreStyleHeader,
                  plain: true,
                  children: [
                    ScoreStyleSelector(
                      selected: session.scoreStyle,
                      onSelect: authViewModel.setScoreStyle,
                    ),
                  ],
                ),
                if (session.isAuthenticated) ...[
                  const SizedBox(height: 22),
                  SettingsSection(
                    title: context.l10n.listLayoutHeader,
                    plain: true,
                    children: [
                      ListLayoutSelector(
                        selected: myListViewModel.viewMode,
                        onSelect: myListViewModel.setViewMode,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 22),
                SettingsSection(
                  title: context.l10n.navStyleHeader,
                  plain: true,
                  children: [
                    NavStyleSelector(
                      selected: session.navStyle,
                      onSelect: authViewModel.setNavStyle,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                SettingsSection(
                  title: context.l10n.detailsSectionHeader,
                  children: [
                    AppSwitchTile(
                      title: context.l10n.dynamicCoverColor,
                      subtitle: context.l10n.dynamicCoverColorSubtitle,
                      value: session.useDynamicCoverTheme,
                      onChanged: authViewModel.setUseDynamicCoverTheme,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
