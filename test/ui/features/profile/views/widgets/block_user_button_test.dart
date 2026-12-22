import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/features/profile/views/widgets/block_user_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _FakeLauncher extends UrlLauncherPlatform {
  final List<String> opened = [];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add(url);
    return true;
  }
}

void main() {
  test('reads who the viewer blocked', () {
    FullUserProfileData parse(Object? value) => FullUserProfileData.fromJson({
      'id': 1,
      'name': 'a',
      'isBlocked': value,
    }, const {});
    expect(parse(true).isBlocked, isTrue);
    expect(parse(true).copyWith(isFollowing: true).isBlocked, isTrue);
    expect(parse(null).isBlocked, isFalse);
  });

  testWidgets('opens the site after a yes and reads the state on return', (
    tester,
  ) async {
    final launcher = _FakeLauncher();
    UrlLauncherPlatform.instance = launcher;
    var returns = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlockUserButton(
            name: 'okabe',
            siteUrl: 'https://anilist.co/user/okabe',
            isBlocked: false,
            onReturn: () => returns++,
          ),
        ),
      ),
    );

    void comeBack() {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    await tester.tap(find.byTooltip('Block'));
    await tester.pumpAndSettle();
    expect(find.text('Block okabe?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    comeBack();
    expect(launcher.opened, isEmpty);
    expect(returns, 0);

    await tester.tap(find.byTooltip('Block'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue on the site'));
    await tester.pumpAndSettle();
    expect(launcher.opened, ['https://anilist.co/user/okabe']);
    comeBack();
    comeBack();
    expect(returns, 1);
  });
}
