import 'dart:typed_data';

import 'package:anix/data/repositories/share_card_repository.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/data/services/image_share_service.dart';
import 'package:anix/domain/models/duo_card_style.dart';
import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/share_card_kind.dart';
import 'package:anix/domain/utils/duo_card.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/duo/view_models/duo_card_view_model.dart';
import 'package:anix/ui/features/duo/views/duo_card_sheet.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_share_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/duo_samples.dart';

class _FakeShareService extends ImageShareService {
  final List<Uint8List> shared = [];
  bool fails = false;

  @override
  Future<void> sharePng(Uint8List bytes, {required String fileName}) async {
    if (fails) throw StateError('no app');
    shared.add(bytes);
  }
}

void main() {
  late _FakeShareService service;
  late ShareCardRepository repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    service = _FakeShareService();
    repository = ShareCardRepository(
      storage: AuthStorageService(),
      shareService: service,
    );
  });

  final comparison = duoComparison([
    duoItem(1, 9, 9),
    duoItem(2, 8, 9),
    duoItem(3, 10, 4),
  ]);

  Future<DuoCardViewModel> pumpSheet(
    WidgetTester tester, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final vm = DuoCardViewModel(repository: repository, comparison: comparison);
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: DuoCardSheet(viewModel: vm),
          ),
        ),
      ),
    );
    // Past the longest the sheet waits for its pictures.
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    return vm;
  }

  testWidgets('picks a look, remembers it and shares it at full size', (
    tester,
  ) async {
    final vm = await pumpSheet(tester);
    expect(vm.style, DuoCardStyle.faces);

    await tester.tap(find.text('Scoreboard'));
    await tester.pumpAndSettle();
    expect(vm.style, DuoCardStyle.scoreboard);
    expect(await repository.loadStyle(ShareCardKind.duo), 'scoreboard');

    await tester.tap(find.text('Share image'));
    // Past the wait for pictures, which run on the test's clock; the drawing
    // itself needs real time.
    await tester.pump(const Duration(seconds: 9));
    for (var i = 0; i < 50 && service.shared.isEmpty; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
    await tester.pumpAndSettle();
    final header = ByteData.sublistView(service.shared.single);
    expect(header.getUint32(16), 1080);
    expect(header.getUint32(20), 1350);
    expect(vm.isSharing, isFalse);
  });

  testWidgets('a swipe picks the look too', (tester) async {
    final vm = await pumpSheet(tester);
    await tester.fling(find.byType(PageView), const Offset(-250, 0), 900);
    await tester.pumpAndSettle();
    expect(vm.style, DuoCardStyle.cover);
  });

  testWidgets('opens on the look last picked and fits large text', (
    tester,
  ) async {
    await repository.saveStyle(ShareCardKind.duo, 'cover');
    final vm = await pumpSheet(tester, textScale: 1.6);
    expect(vm.style, DuoCardStyle.cover);
    expect(tester.takeException(), isNull);
  });

  test('a failed share is reported and can be tried again', () async {
    final vm = DuoCardViewModel(repository: repository, comparison: comparison);
    addTearDown(vm.dispose);
    service.fails = true;
    expect(await vm.share(() async => Uint8List(1)), isFalse);
    expect(vm.isSharing, isFalse);
    service.fails = false;
    expect(await vm.share(() async => Uint8List(1)), isTrue);
  });

  final cases = <String, DuoComparison>{
    'one loved title': duoComparison([duoItem(1, 9, 9)], percent: 31),
    'nothing shared': duoComparison(const [], percent: 0),
    'only fights': duoComparison([duoItem(1, 10, 2)], percent: 12),
    'no scores': duoComparison([duoItem(1, 0, 0), duoItem(2, 0, 0)]),
    'everything at its longest': duoComparison(
      percent: 100,
      me: 'abcdefghijklmnopqrst',
      friend: 'WWWWWWWWWWWWWWWWWWWW',
      [
        for (var i = 1; i < 6; i++)
          duoItem(
            i,
            i == 5 ? 10 : 8.5,
            i == 5 ? 1.5 : 9.5,
            title: 'A Title That Never Ends, Because Light Novels Exist $i',
          ),
      ],
    ),
  };
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('every look holds every comparison ($locale)', (tester) async {
      for (final MapEntry(key: name, value: comparison) in cases.entries) {
        for (final style in DuoCardStyle.values) {
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Center(
                child: DuoShareCard(card: DuoCard.of(comparison), style: style),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$name, $style');
        }
      }
    });
  }
}
