import 'dart:async';
import 'dart:ui' as ui;

import 'package:anix/ui/core/widgets/baked_image.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A picture that arrives when the test says so.
class _Source extends ImageStreamCompleter {
  void show(ui.Image image) => setImage(ImageInfo(image: image.clone()));

  bool get isHeard => hasListeners;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final cache = PaintingBinding.instance.imageCache;

  tearDown(() {
    cache
      ..clear()
      ..clearLiveImages();
  });

  /// What is loaded for [url] from now on.
  Future<_Source> sourceOf(String url) async {
    final key = await ResizeImage(
      CachedNetworkImageProvider(url),
      width: 10,
    ).obtainKey(ImageConfiguration.empty);
    final source = _Source();
    cache.putIfAbsent(key, () => source);
    return source;
  }

  Future<ui.Image> picture(WidgetTester tester) async {
    final image = await tester.runAsync(
      () => createTestImage(width: 10, height: 10, cache: false),
    );
    addTearDown(image!.dispose);
    return image;
  }

  Widget baked(String url, Future<ui.Image> Function(ui.Image) bake) =>
      Directionality(
        textDirection: TextDirection.ltr,
        child: BakedImage(
          url: url,
          decodeWidth: 10,
          bake: bake,
          fadeIn: Duration.zero,
        ),
      );

  ui.Image? shown(WidgetTester tester) =>
      tester.widget<RawImage>(find.byType(RawImage)).image;

  testWidgets('bakes the first frame only, then lets the source go', (
    tester,
  ) async {
    final source = await sourceOf('a');
    final frame = await picture(tester);
    var bakes = 0;
    await tester.pumpWidget(
      baked('a', (image) async {
        bakes++;
        return image.clone();
      }),
    );
    source.show(frame);
    await tester.pump();
    source.show(await picture(tester));
    await tester.pump();
    expect(bakes, 1);
    expect(source.isHeard, isFalse);
    expect(shown(tester)!.isCloneOf(frame), isTrue);

    // Out of sight the app empties the cache, which ends the source.
    cache
      ..clear()
      ..clearLiveImages();
    tester.binding.scheduleFrame();
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('a picture that changes meanwhile shows the new one', (
    tester,
  ) async {
    final first = await sourceOf('a');
    final second = await sourceOf('b');
    final old = await picture(tester);
    final latest = await picture(tester);
    final held = Completer<void>();
    await tester.pumpWidget(
      baked('a', (image) async {
        final copy = image.clone();
        await held.future;
        return copy;
      }),
    );
    first.show(old);
    await tester.pumpWidget(baked('b', (image) async => image.clone()));
    second.show(latest);
    await tester.pump();
    held.complete();
    await tester.pumpAndSettle();
    expect(shown(tester)!.isCloneOf(latest), isTrue);
  });
}
