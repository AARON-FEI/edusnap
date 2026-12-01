import 'dart:io';
import 'dart:ui';

import 'package:edusnap/theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('The opaque 1024 px logo contains all four theme colors', () async {
    final source = await File('assets/icon.png').readAsBytes();
    final codec = await instantiateImageCodec(source);
    addTearDown(codec.dispose);
    final image = (await codec.getNextFrame()).image;
    addTearDown(image.dispose);
    expect(image.width, 1024);
    expect(image.height, 1024);

    final scheme = eduSnapTheme.colorScheme;
    final remainingColors = {
      for (final color in [
        scheme.primary,
        scheme.secondary,
        scheme.tertiary,
        scheme.surface,
      ])
        ((color.toARGB32() & 0xFFFFFF) << 8) | 0xFF,
    };
    expect(remainingColors, hasLength(4));
    final pixels = (await image.toByteData(format: ImageByteFormat.rawRgba))!;
    var hasTransparency = false;
    for (var i = 0; i < pixels.lengthInBytes; i += 4) {
      final rgba = pixels.getUint32(i);
      hasTransparency |= (rgba & 0xFF) != 0xFF;
      remainingColors.remove(rgba);
    }
    expect(hasTransparency, isFalse);
    expect(remainingColors, isEmpty);
  });
}
