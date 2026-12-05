import 'dart:ui' as ui;

import 'package:dance_move_generator/dance_gif.dart';
import 'package:dance_move_generator/dance_instructions.dart';
import 'package:dance_move_generator/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Hiển thị hai GIF, đổi tốc độ và đổi hướng dẫn', (tester) async {
    await tester.runAsync(() async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      const originalFolder = 'assets/26 điệu nhảy GIF/';
      const modelFolder = 'assets/dance_3d/';
      final assets = manifest.listAssets();
      final originals = assets
          .where(
            (path) => path.startsWith(originalFolder) && path.endsWith('.gif'),
          )
          .toSet();
      final models = assets
          .where(
            (path) => path.startsWith(modelFolder) && path.endsWith('.gif'),
          )
          .toSet();
      expect(originals, hasLength(25));
      expect(
        models,
        originals
            .map((path) => path.replaceFirst(originalFolder, modelFolder))
            .toSet(),
      );
      String idFor(String path) =>
          path.substring(originalFolder.length).split(' - ').first;
      expect(danceInstructions.keys.toSet(), originals.map(idFor).toSet());

      await tester.pumpWidget(const MyApp());
      await tester.pump();
      final images = find.byType(Image);
      expect(images, findsNWidgets(2));
      expect(
        tester.getTopLeft(images.first).dx,
        lessThan(tester.getTopLeft(images.last).dx),
      );

      ExactAssetImage assetAt(Finder finder) =>
          tester.widget<Image>(finder).image as ExactAssetImage;
      final first = assetAt(images.first);
      expect(originals, contains(first.assetName));
      expect(
        assetAt(images.last).assetName,
        first.assetName.replaceFirst(originalFolder, modelFolder),
      );
      expect(first.bundle, rootBundle);
      expect(assetAt(images.last).bundle, rootBundle);
      expect(find.text('Cách nhảy'), findsNothing);
      final instructions = find.text(
        danceInstructions[idFor(first.assetName)]!,
      );
      expect(instructions, findsOneWidget);
      final textTheme = Theme.of(tester.element(instructions)).textTheme;
      expect(
        tester.widget<Text>(instructions).style!.fontSize,
        textTheme.bodyMedium!.fontSize! * 1.5,
      );

      final originalHeight = tester.getSize(images.first).height;
      await tester.binding.setSurfaceSize(const Size(800, 800));
      await tester.pump();
      expect(tester.getSize(images.first).height, greaterThan(originalHeight));
      await tester.binding.setSurfaceSize(const Size(390, 420));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(images.first).height, greaterThan(100));
      await tester.binding.setSurfaceSize(null);
      await tester.pump();

      await tester.tap(find.text('×0,5'));
      await tester.pump();
      expect(assetAt(images.first).bundle, isA<HalfSpeedGifBundle>());
      expect(assetAt(images.last).bundle, same(assetAt(images.first).bundle));
      for (final image in [assetAt(images.first), assetAt(images.last)]) {
        final normal = await _loopDuration(rootBundle, image.assetName);
        final slow = await _loopDuration(image.bundle!, image.assetName);
        expect(slow, normal * 2);
      }

      final nextButton = find.text('Điệu nhảy tiếp theo');
      await tester.ensureVisible(nextButton);
      await tester.tap(nextButton);
      await tester.pump();
      final next = assetAt(images.first);
      expect(next.assetName, isNot(first.assetName));
      expect(
        assetAt(images.last).assetName,
        next.assetName.replaceFirst(originalFolder, modelFolder),
      );
      expect(next.bundle, isA<HalfSpeedGifBundle>());
      expect(
        find.text(danceInstructions[idFor(next.assetName)]!),
        findsOneWidget,
      );

      await tester.tap(find.text('×1'));
      await tester.pump();
      expect(assetAt(images.first).bundle, rootBundle);
      expect(assetAt(images.last).bundle, rootBundle);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}

Future<Duration> _loopDuration(AssetBundle bundle, String asset) async {
  final bytes = await bundle.load(asset);
  final codec = await ui.instantiateImageCodec(
    bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
    targetWidth: 32,
  );
  try {
    var duration = Duration.zero;
    for (var index = 0; index < codec.frameCount; index++) {
      final frame = await codec.getNextFrame();
      duration += frame.duration;
      frame.image.dispose();
    }
    return duration;
  } finally {
    codec.dispose();
  }
}
