// AniX's side of its forum through the screens, in Portuguese and with large
// text.

import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/anix_forum_screens.dart';
import '../../../../helpers/fake_anix_forum.dart';

Future<ForumWorld> _team(List<Object> queue) async {
  final world = await ForumWorld.create();
  world.storage.teamKey = 'team';
  world.server.answers['GET queue'] = {'items': queue};
  return world;
}

Future<void> _thread(BuildContext context) => AppRoutes.aniXThread(context, 1);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('answers, refuses with a reason and approves, one at a time', (
    tester,
  ) async {
    final world = await _team([
      queueJson('thread', 1),
      queueJson('thread', 2, more: {'type': 'question'}),
      queueJson('post', 3),
    ]);
    await openForumScreen(tester, world, AppRoutes.aniXModeration);
    expect(find.text('3 esperam'), findsOneWidget);
    expect(find.textContaining('Sugestão pública'), findsOneWidget);
    expect(find.text('Depois desta'), findsOneWidget);

    await tapIt(tester, find.text('Aprovar e responder'));
    await tester.enterText(find.byType(TextField), 'Boa ideia!');
    await tester.pump();
    await tapIt(tester, find.text('Planejada'));
    await tapIt(tester, find.text('Publicar e responder'));
    expect(world.server.calls.last.path, 'threads/1/posts');
    expect(world.server.calls.last.body['progress'], 'planned');
    expect(find.text('2 esperam'), findsOneWidget);

    await tapIt(tester, find.text('Recusar'));
    await tapIt(tester, find.text('Outro motivo'));
    await tester.enterText(find.byType(TextField), 'Isso já existe no app');
    await tester.pump();
    await tapIt(tester, find.text('Recusar').last);
    expect(world.server.calls.last.path, 'threads/2');
    expect(world.server.calls.last.body['note'], 'Isso já existe no app');

    expect(find.text('Em “Thread 50”'), findsOneWidget);
    await tapIt(tester, find.text('Aprovar'));
    expect(world.server.calls.last.path, 'posts/3');
    expect(find.text('Tudo em dia'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('bans who was reported only after asking, and undoes it', (
    tester,
  ) async {
    final world = await _team([
      queueJson('reported_post', 3, more: {'notes': 'De novo ele'}),
      queueJson('message', 4),
    ]);
    world.server.answers['POST posts/3/ban'] = {'person': 12, 'name': 'zoe'};
    await openForumScreen(tester, world, AppRoutes.aniXModeration);
    expect(find.textContaining('Spam ou propaganda'), findsOneWidget);
    expect(find.text('De novo ele'), findsOneWidget);
    await tapIt(tester, find.text('Excluir e banir a pessoa'));
    await tapIt(tester, find.text('Cancelar'));
    expect(world.server.asked, isNot(contains('POST posts/3/ban')));
    await tapIt(tester, find.text('Excluir e banir a pessoa'));
    await tapIt(tester, find.text('Banir'));
    expect(world.server.asked, contains('POST posts/3/ban'));
    await tapIt(tester, find.text('Desfazer'));
    expect(world.server.asked, contains('DELETE bans/12'));
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('answers a thread as AniX, with the step, and closes it', (
    tester,
  ) async {
    final world = await _team([]);
    world.server.answers['GET threads/1?page=1'] = wholeThreadJson(
      1,
      posts: [postJson(9)],
    );
    await openForumScreen(tester, world, _thread);
    await tapIt(tester, find.textContaining('Também quero'));
    expect(find.textContaining('fala como AniX'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));

    await tapIt(tester, find.text('Responder').last);
    expect(find.text('Responder como AniX'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Já fizemos');
    await tester.pump();
    await tapIt(tester, find.text('Concluída').last);
    await tapIt(tester, find.text('Enviar'));
    final sent = world.server.calls.firstWhere((c) => c.method == 'POST');
    expect(sent.body, {
      'text': 'Já fizemos',
      'progress': 'done',
      'publish': false,
      'main': true,
    });
    await tester.pump(const Duration(seconds: 5));
    await settleForum(tester);

    await tapIt(tester, find.byIcon(AppIcons.more).last);
    await tapIt(tester, find.text('Fechar para respostas'));
    expect(world.server.calls.lastWhere((c) => c.method == 'PATCH').body, {
      'locked': true,
    });
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('sees a private conversation from the other side', (
    tester,
  ) async {
    final world = await _team([]);
    world.server.answers['GET threads/1?page=1'] = wholeThreadJson(
      1,
      type: 'question',
      posts: [
        postJson(2, more: {'team': true, 'name': null, 'text': 'Oi!'}),
      ],
      more: {'private': true},
    );
    await openForumScreen(tester, world, _thread);
    expect(find.text('Só mika e o AniX veem esta conversa'), findsOneWidget);
    double left(String text) =>
        tester.getTopLeft(find.text(text, findRichText: true)).dx;
    expect(left('Oi!'), greaterThan(180));
    await tester.enterText(find.byType(TextField), 'Resolvido');
    await tester.pump();
    await tapIt(tester, find.byIcon(AppIcons.send));
    expect(
      world.server.calls.firstWhere((c) => c.method == 'POST').body.keys,
      isNot(contains('name')),
    );
  });

  testWidgets('an empty list does not ask AniX to write', (tester) async {
    final world = await _team([]);
    // Lists open from the forum's page, which knows who speaks.
    await world.viewModel.load();
    await openForumScreen(
      tester,
      world,
      (context) => AppRoutes.aniXThreads(context, AniXThreadType.suggestion),
    );
    expect(find.text('O que você aprovar aparece aqui.'), findsOneWidget);
    expect(find.byIcon(AppIcons.edit), findsNothing);
  });

  testWidgets('stops moderating after asking', (tester) async {
    final world = await _team([]);
    await openForumScreen(tester, world, AppRoutes.aniXModeration);
    await tapIt(tester, find.byIcon(AppIcons.more).last);
    await tapIt(tester, find.text('Parar de moderar neste celular'));
    await tapIt(tester, find.text('Parar'));
    expect(world.server.asked, contains('DELETE me'));
    expect(world.storage.teamKey, isNull);
    expect(find.text('abrir'), findsOneWidget);
  });
}
