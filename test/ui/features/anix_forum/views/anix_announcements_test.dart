// AniX's announcements through their screens, in Portuguese and large text.

import 'package:anix/domain/models/anix_announcement.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/anix_forum_screens.dart';
import '../../../../helpers/fake_anix_forum.dart';

const _list = 'GET announcements?page=1';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<ForumWorld> team() async {
    final world = await ForumWorld.create();
    world.storage.teamKey = 'team';
    await world.viewModel.load();
    world.server.calls.clear();
    return world;
  }

  testWidgets('anyone reads them, in their language when there is one', (
    tester,
  ) async {
    final world = await ForumWorld.create(signedIn: false);
    world.server.answers[_list] = {
      'items': [
        announcementJson(
          2,
          texts: {
            'en': {'title': 'New list', 'text': 'In English'},
            'pt': {'title': 'Lista nova', 'text': 'Em português'},
          },
        ),
        announcementJson(1),
      ],
    };
    await openForumScreen(tester, world, AppRoutes.aniXAnnouncements);
    expect(find.text('Lista nova'), findsOneWidget);
    expect(find.text('New list'), findsNothing);
    expect(find.text('News 1'), findsOneWidget);
    expect(find.byIcon(AppIcons.more), findsNothing);
    expect(find.text('Anunciar'), findsNothing);
  });

  testWidgets('AniX writes in one language or more, whole ones only', (
    tester,
  ) async {
    final world = await team();
    await openForumScreen(tester, world, AppRoutes.announceAsAniX);
    FilledButton publish() => tester.widget(find.byType(FilledButton));
    expect(publish().onPressed, isNull);
    await tester.enterText(find.byType(TextField).first, 'Lista nova');
    await tester.enterText(find.byType(TextField).last, 'Chegou.');
    await tester.pump();
    expect(publish().onPressed, isNotNull);

    await tester.ensureVisible(find.text('English'));
    await tapIt(tester, find.text('English'));
    await tester.enterText(find.byType(TextField).first, 'New list');
    await tester.pump();
    expect(publish().onPressed, isNull);
    expect(find.text('Falta o título ou o texto em English.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'It is here.');
    await tester.pump();

    // A failure keeps what was written.
    world.server.answers['POST announcements'] = 'limit';
    await tapIt(tester, find.text('Publicar'));
    expect(find.text('New list'), findsOneWidget);
    expect(world.viewModel.announcementDraft, hasLength(2));

    world.server.answers['POST announcements'] = {'id': 1};
    await tapIt(tester, find.text('Publicar'));
    expect(world.server.calls.last.key, 'Bearer team');
    expect(
      world.server.calls.lastWhere((c) => c.method == 'POST').body['texts'],
      {
        'pt': {'title': 'Lista nova', 'text': 'Chegou.'},
        'en': {'title': 'New list', 'text': 'It is here.'},
      },
    );
    expect(find.text('Anúncio publicado'), findsOneWidget);
    expect(world.viewModel.announcementDraft, isEmpty);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('AniX corrects one, which leaves the draft alone, and deletes', (
    tester,
  ) async {
    final world = await team();
    world.server.answers[_list] = {
      'items': [announcementJson(3)],
    };
    world.viewModel.keepAnnouncementDraft({
      'pt': AniXAnnouncementText(title: 'Rascunho'),
    });
    await openForumScreen(tester, world, AppRoutes.aniXAnnouncements);
    await tapIt(tester, find.byIcon(AppIcons.more));
    await tapIt(tester, find.text('Corrigir anúncio'));
    expect(find.text('Ninguém é avisado de novo.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'News, corrected');
    await tester.pump();
    await tapIt(tester, find.text('Publicar'));
    final sent = world.server.calls.firstWhere((c) => c.method == 'PUT');
    expect(sent.path, 'announcements/3');
    expect(sent.body['texts'], {
      'en': {'title': 'News, corrected', 'text': 'The __text__ of 3'},
    });
    expect(world.viewModel.announcementDraft['pt']!.title, 'Rascunho');
    await tester.pump(const Duration(seconds: 5));

    world.server.answers[_list] = {'items': <Object>[]};
    await tapIt(tester, find.byIcon(AppIcons.more));
    await tapIt(tester, find.text('Excluir'));
    await tapIt(tester, find.text('Excluir'));
    expect(world.server.asked, contains('DELETE announcements/3'));
    expect(find.text('Nenhum anúncio ainda'), findsOneWidget);
  });
}
