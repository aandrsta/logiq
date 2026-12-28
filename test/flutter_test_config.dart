import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Measure actual labels instead of Flutter Test's square placeholder glyphs.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final font in const {
    'Plex': 'IBMPlexSans',
    'Space': 'SpaceGrotesk',
    'Counter': 'IBMPlexMono-Medium',
    'Japanese': 'NotoSansJP',
  }.entries) {
    await (FontLoader(
      font.key,
    )..addFont(rootBundle.load('assets/fonts/${font.value}.ttf'))).load();
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  await testMain();
}
