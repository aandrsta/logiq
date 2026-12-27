import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:logiq/scenes.dart';
import 'package:logiq/scene_art.dart';

Future<Uint32List> pixels(Scene scene, bool second) async {
  final recorder = PictureRecorder();
  SceneArt(scene, second, [], -1).paint(Canvas(recorder), const Size(160, 90));
  final picture = recorder.endRecording();
  final image = await picture.toImage(160, 90);
  final bytes = await image.toByteData(format: ImageByteFormat.rawRgba);
  image.dispose();
  picture.dispose();
  return bytes!.buffer.asUint32List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Setiap piksel yang berubah bisa disentuh, setiap target punya perubahan nyata', () async {
    for (final scene in [
      ...scenes,
      for (int id = 9; id < 36; id++)
        for (int i = 1; i <= 8; i++) variant(id, i),
    ]) {
      final a = await pixels(scene, false), b = await pixels(scene, true);
      final changes = List.filled(scene.changes.length, 0);
      for (int i = 0; i < a.length; i++) {
        if (a[i] == b[i]) continue;
        final target = hitSpot(
          scene,
          (i % 160 + .5) / 160,
          (i ~/ 160 + .5) / 90,
        );
        if (target < 0) {
          fail(
            '${scene.name} · piksel di luar sasaran (${i % 160}, ${i ~/ 160})',
          );
        }
        changes[target]++;
      }
      for (final (i, count) in changes.indexed) {
        expect(
          count,
          greaterThan(12),
          reason: '${scene.name} · ${scene.changes[i]}',
        );
      }
    }
  });
}
