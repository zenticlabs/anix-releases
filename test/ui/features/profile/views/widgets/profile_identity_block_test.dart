import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_identity_block.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  const data = FullUserProfileData(profile: UserProfile(id: 1, name: 'Neko'));

  Widget block({VoidCallback? onTapAvatar}) => wrapCardForTest(
    child: ProfileIdentityBlock(
      centered: true,
      data: data,
      isOwnProfile: true,
      aboutExpanded: false,
      onToggleAbout: () {},
      onTapFollowers: () {},
      onTapFollowing: () {},
      onTapAvatar: onTapAvatar,
    ),
  );

  testWidgets('own avatar is a button with an edit badge', (tester) async {
    var taps = 0;
    await tester.pumpWidget(block(onTapAvatar: () => taps++));

    expect(find.byIcon(AppIcons.editImage), findsOneWidget);
    await tester.tap(find.byTooltip('Avatar and banner'));
    expect(taps, 1);
  });

  testWidgets('no badge without onTapAvatar', (tester) async {
    await tester.pumpWidget(block());

    expect(find.byIcon(AppIcons.editImage), findsNothing);
    expect(find.byTooltip('Avatar and banner'), findsNothing);
  });
}
