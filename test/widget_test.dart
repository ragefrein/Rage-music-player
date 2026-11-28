import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ragemusicplayer/screens/audio_screen.dart';
import 'package:ragemusicplayer/screens/collection_detail_screen.dart';
import 'package:ragemusicplayer/screens/home_screen.dart';
import 'package:ragemusicplayer/screens/settings_screen.dart';
import 'package:ragemusicplayer/screens/tracks_screen.dart';
import 'package:ragemusicplayer/services/audio_provider.dart';
import 'package:ragemusicplayer/theme/rage_theme.dart';

Widget _wrapScreen(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  double textScale = 1.0,
}) {
  return ChangeNotifierProvider<AudioProvider>(
    create: (_) => AudioProvider(),
    child: MaterialApp(
      theme: RageTheme.light(),
      darkTheme: RageTheme.dark(),
      themeMode: mode,
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          textScaler: TextScaler.linear(textScale),
        ),
        child: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  test('RageTheme provides crisp light default and dark editorial palettes',
      () {
    final light = RageTheme.light();
    final dark = RageTheme.dark();

    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.extension<RagePalette>()?.canvas, const Color(0xFFFFFFFF));
    expect(light.extension<RagePalette>()?.accent, const Color(0xFFE11D2E));
    expect(dark.extension<RagePalette>()?.canvas, const Color(0xFF0C0C0C));
  });

  testWidgets('HomeScreen renders editorial sections cleanly in light & 1.3x scale',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _wrapScreen(
        HomeScreen(
          onOpenSettings: () {},
          onOpenTracks: () {},
          onOpenPlayer: () {},
        ),
        mode: ThemeMode.light,
        textScale: 1.3,
      ),
    );
    await tester.pump();

    expect(find.text('Playlist'), findsOneWidget);
    expect(find.text('Albums'), findsOneWidget);
    expect(find.text('My Favorites'), findsOneWidget);
  });

  testWidgets('Tracks, My Device, Profile & Detail screens render cleanly in dark mode',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final screen in [
      const TracksScreen(),
      const AudioScreen(),
      const SettingsScreen(),
      const CollectionDetailScreen.playlist(
        title: 'My Favorites',
        subtitle: '0 Tracks',
        songs: [],
      ),
    ]) {
      await tester.pumpWidget(
        _wrapScreen(screen, mode: ThemeMode.dark, textScale: 1.3),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });
}
