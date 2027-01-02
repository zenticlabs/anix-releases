// AniX's forum through its screens, in Portuguese and with large text.

import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_answer_card.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_steps.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/anix_forum_screens.dart';
import '../../../../helpers/fake_anix_forum.dart';

Future<void> _thread(BuildContext context) => AppRoutes.aniXThread(context, 1);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('writes for AniX only, after the terms, and sees it', (
    tester,
  ) async {
    final world = await ForumWorld.create();
    world.server.answers
      ..['POST threads'] = {'id': 1}
      ..['GET threads/1?page=1'] = wholeThreadJson(
        1,
        type: 'question',
        more: {'private': true, 'mine': true},
      );
    await openForumScreen(tester, world, AppRoutes.writeToAniX);
    expect(find.text('O que você quer contar?'), findsOneWidget);
    await tapIt(tester, find.text('Dúvida'));
    await tester.enterText(find.byType(TextField).first, 'Como faço?');
    await tester.enterText(find.byType(TextField).last, 'Não achei.');
    await tester.pump();
    await tapIt(tester, find.text('Todos veem'));
    await tapIt(tester, find.text('Só o AniX'));

    // Giving up on the terms goes back to what was being written.
    await tapIt(tester, find.text('Enviar'));
    expect(find.text('O que o fórum guarda'), findsOneWidget);
    await tapIt(tester, find.text('O que o fórum guarda'));
    expect(find.textContaining('Nunca o acesso'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settleForum(tester);
    await tester.binding.handlePopRoute();
    await settleForum(tester);
    expect(world.server.calls, isEmpty);
    expect(find.text('Como faço?'), findsOneWidget);

    await tapIt(tester, find.text('Enviar'));
    await tapIt(tester, find.text('Aceitar os termos e continuar'));
    final sent = world.server.calls.single;
    expect(sent.body['type'], 'question');
    expect(sent.body['private'], isTrue);
    expect(find.text('Recebemos!'), findsOneWidget);
    await tapIt(tester, find.text('Ver a minha'));
    expect(find.text('Só você e o AniX veem esta conversa'), findsOneWidget);
  });

  testWidgets('a guest is told to sign in instead', (tester) async {
    final world = await ForumWorld.create(signedIn: false);
    await openForumScreen(tester, world, AppRoutes.writeToAniX);
    expect(find.textContaining('Entre com sua conta'), findsOneWidget);
    expect(find.text('O que você quer contar?'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets("AniX's answer has its card and steps, others reply below", (
    tester,
  ) async {
    final world = await ForumWorld.create();
    final answer = postJson(
      8,
      more: {'team': true, 'name': null, 'text': 'Boa ideia!'},
    );
    world.server.answers['GET threads/1?page=1'] = wholeThreadJson(
      1,
      posts: [
        answer,
        postJson(9),
        postJson(
          10,
          more: {'mine': true, 'publication': 'waiting', 'text': 'Eu também'},
        ),
      ],
      more: {'progress': 'planned', 'answer': answer},
    );
    await openForumScreen(tester, world, _thread);
    final card = find.byType(AniXAnswerCard);
    expect(
      find.descendant(of: card, matching: find.byType(AniXSteps)),
      findsOneWidget,
    );
    expect(find.text('Boa ideia!', findRichText: true), findsOneWidget);
    expect(
      find.textContaining('Aguardando aprovação', findRichText: true),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(card).dy,
      lessThan(tester.getTopLeft(find.text('Respostas')).dy),
    );

    // Reports the other person's reply.
    await tapIt(tester, find.byTooltip('Mais opções').first);
    await tapIt(tester, find.text('Denunciar'));
    await tapIt(tester, find.text('Spoiler sem aviso'));
    await tapIt(tester, find.text('Denunciar').last);
    final sent = world.server.calls.last;
    expect((sent.path, sent.body['reason']), ('posts/9/report', 'spoiler'));
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('one refused says why and takes no reply', (tester) async {
    final world = await ForumWorld.create();
    world.server.answers['GET threads/1?page=1'] = wholeThreadJson(
      1,
      more: {'mine': true, 'publication': 'refused', 'refusal': 'off_topic'},
    );
    await openForumScreen(tester, world, _thread);
    expect(find.text('Não foi publicada'), findsOneWidget);
    expect(find.textContaining('só para falar do app'), findsOneWidget);
    expect(find.text('Responder'), findsNothing);
    await tapIt(tester, find.text('Excluir'));
    await tapIt(tester, find.text('Excluir').last);
    expect(world.server.asked, contains('DELETE threads/1'));
    expect(find.text('abrir'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a refused reply says why to who wrote it', (tester) async {
    final world = await ForumWorld.create();
    world.server.answers['GET threads/1?page=1'] = wholeThreadJson(
      1,
      posts: [
        for (final (id, refusal, note) in [
          (4, 'duplicate', null),
          (5, 'other', 'Conte o nome do anime.'),
        ])
          postJson(
            id,
            more: {
              'mine': true,
              'publication': 'refused',
              'refusal': refusal,
              'refusal_note': note,
            },
          ),
      ],
    );
    await openForumScreen(tester, world, _thread);
    expect(find.text('Já existe uma igual.'), findsOneWidget);
    expect(find.text('Conte o nome do anime.'), findsOneWidget);
  });

  testWidgets('goes on with a private conversation', (tester) async {
    final world = await ForumWorld.create();
    world.server.answers['GET threads/1?page=1'] = wholeThreadJson(
      1,
      type: 'problem',
      posts: [
        postJson(2, more: {'team': true, 'name': null, 'text': 'Oi!'}),
      ],
      more: {'private': true, 'mine': true},
    );
    await openForumScreen(tester, world, _thread);
    expect(find.text('AniX'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Obrigada');
    await tester.pump();
    world.server.answers['POST threads/1/posts'] = 'too_fast';
    await tapIt(tester, find.byIcon(AppIcons.send));
    expect(find.text('Obrigada'), findsOneWidget, reason: 'kept');
    world.server.answers.remove('POST threads/1/posts');
    await tapIt(tester, find.byIcon(AppIcons.send));
    expect(world.server.asked, contains('POST threads/1/posts'));
    expect(find.text('Obrigada'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('votes in the list of suggestions', (tester) async {
    final world = await ForumWorld.create();
    world.server.answers
      ..['GET threads?type=suggestion&page=1'] = {
        'items': [threadJson(1)],
      }
      ..['PUT threads/1/vote'] = {'votes': 4};
    await openForumScreen(
      tester,
      world,
      (context) => AppRoutes.aniXThreads(context, AniXThreadType.suggestion),
    );
    await tapIt(tester, find.text('3'));
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('shows its own, lets go of a block and erases it all', (
    tester,
  ) async {
    final world = await ForumWorld.create();
    world.server.answers
      ..['GET mine'] = {
        'items': [
          threadJson(1, more: {'private': true, 'unread': true}),
          threadJson(2, type: 'problem', more: {'publication': 'waiting'}),
        ],
      }
      ..['GET blocks'] = {
        'items': [
          {'id': 4, 'name': 'troll', 'avatar': null},
        ],
      };
    await openForumScreen(tester, world, AppRoutes.aniXMine);
    expect(find.textContaining('Sugestão privada'), findsOneWidget);
    expect(find.textContaining('Problema público'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Novidade do AniX')), findsOneWidget);
    await tapIt(tester, find.text('Desbloquear'));
    expect(world.server.asked, contains('DELETE blocks/4'));

    await tapIt(tester, find.text('Excluir meus dados do fórum'));
    await tapIt(tester, find.text('Cancelar'));
    expect(world.server.asked, isNot(contains('DELETE me')));
    await tapIt(tester, find.text('Excluir meus dados do fórum'));
    await tapIt(tester, find.text('Excluir'));
    expect(world.server.asked, contains('DELETE me'));
    expect(world.storage.key, isNull);
    expect(find.text('Nada seu por aqui'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });
}
