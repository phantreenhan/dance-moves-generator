import 'package:dance_move_generator/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Chọn GIF khi mở trang và đổi GIF khi bấm nút', (tester) async {
    await tester.runAsync(() async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final gifs = manifest.listAssets().where((path) => path.endsWith('.gif'));
      expect(gifs, hasLength(26));

      await tester.pumpWidget(const MyApp());
      final nextButton = find.text('Điệu nhảy tiếp theo');
      await tester.pump();
      final image = find.byType(Image);
      final first = tester.widget<Image>(image).image as AssetImage;
      expect(gifs, contains(first.assetName));

      await tester.tap(nextButton);
      await tester.pump();
      final next = tester.widget<Image>(image).image as AssetImage;
      expect(gifs, contains(next.assetName));
      expect(next.assetName, isNot(first.assetName));
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
