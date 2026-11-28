import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ragemusicplayer/theme/rage_theme.dart';

void main() {
  test('RageTheme provides crisp light default and dark editorial palettes', () {
    final light = RageTheme.light();
    final dark = RageTheme.dark();

    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.extension<RagePalette>()?.canvas, const Color(0xFFFFFFFF));
    expect(light.extension<RagePalette>()?.accent, const Color(0xFFE11D2E));
    expect(dark.extension<RagePalette>()?.canvas, const Color(0xFF0C0C0C));
  });
}
