import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import 'services/audio_provider.dart';
import 'theme/rage_theme.dart';
import 'screens/home_screen.dart';
import 'screens/tracks_screen.dart';
import 'screens/discover_screen.dart';
import 'screens/now_playing_screen.dart';
import 'screens/collection_detail_screen.dart';
import 'screens/audio_screen.dart';
import 'screens/settings_screen.dart';
import 'widgets/mini_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AudioProvider()..init()),
      ],
      child: const RageMusicApp(),
    ),
  );
}

class RageMusicApp extends StatelessWidget {
  const RageMusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<AudioProvider, ThemeMode>(
      (p) => p.themeMode,
    );

    return MaterialApp(
      title: 'Rage Music',
      debugShowCheckedModeBanner: false,
      theme: RageTheme.light(),
      darkTheme: RageTheme.dark(),
      themeMode: themeMode,
      home: const MainShellScreen(),
    );
  }
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  void _openOutputSheet() {
    final audio = context.read<AudioProvider>();
    final p = context.palette;
    final outputs = [
      ('Device Speaker', PhosphorIconsRegular.speakerHigh),
      ('Wired Headphones', PhosphorIconsRegular.headphones),
      ('Bluetooth Audio', PhosphorIconsRegular.bluetooth),
    ];

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: p.hairline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Audio Output',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ...outputs.map((entry) {
                  final selected = audio.outputDevice == entry.$1;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: PhosphorIcon(
                      entry.$2,
                      color: selected ? p.accent : p.ink,
                      size: 22,
                    ),
                    title: Text(
                      entry.$1,
                      style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                            color: selected ? p.accent : p.ink,
                          ),
                    ),
                    trailing: selected
                        ? PhosphorIcon(
                            PhosphorIconsBold.check,
                            color: p.accent,
                            size: 18,
                          )
                        : null,
                    onTap: () {
                      audio.setOutputDevice(entry.$1);
                      Navigator.pop(ctx);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openNowPlaying() {
    final audio = context.read<AudioProvider>();
    final song = audio.currentSong ??
        (audio.songs.isNotEmpty ? audio.songs.first : null);
    if (song == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No local tracks available yet.')),
      );
      return;
    }
    if (audio.currentSong == null) {
      audio.playSong(song);
    }
    NowPlayingScreen.open(context, onOpenOutput: _openOutputSheet);
  }

  void _openPlaylistDetail(EditorialPlaylist playlist) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CollectionDetailScreen.playlist(
          title: playlist.name,
          subtitle: playlist.subtitle,
          songs: playlist.songs,
          isCustomPlaylist: !playlist.isSystem,
          playlistSeed: playlist.name.hashCode,
        ),
      ),
    );
  }

  void _openAlbumDetail(EditorialAlbum album) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CollectionDetailScreen.album(
          title: album.name,
          subtitle: album.artist,
          songs: album.songs,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isLight = Theme.of(context).brightness == Brightness.light;

    final screens = <Widget>[
      HomeScreen(
        onOpenSettings: () => _selectTab(4),
        onOpenTracks: () => _selectTab(1),
        onOpenPlayer: _openNowPlaying,
        onOpenPlaylist: _openPlaylistDetail,
        onOpenAlbum: _openAlbumDetail,
      ),
      const TracksScreen(),
      const DiscoverScreen(),
      const AudioScreen(),
      SettingsScreen(onOpenOutput: _openOutputSheet),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
        statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: p.canvas,
        systemNavigationBarIconBrightness:
            isLight ? Brightness.dark : Brightness.light,
      ),
      child: PopScope(
        canPop: _selectedIndex == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _selectedIndex != 0) {
            _selectTab(0);
          }
        },
        child: Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: screens,
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MiniPlayer(
                onTapOpenPlayer: _openNowPlaying,
                onTapOutput: _openOutputSheet,
              ),
              _EditorialBottomNav(
                currentIndex: _selectedIndex,
                onTap: _selectTab,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditorialBottomNav extends StatelessWidget {
  const _EditorialBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static final _items = [
    (PhosphorIconsLight.house, PhosphorIconsFill.house, 'Home'),
    (PhosphorIconsLight.newspaper, PhosphorIconsFill.newspaper, 'Tracks'),
    (
      PhosphorIconsLight.magnifyingGlass,
      PhosphorIconsBold.magnifyingGlass,
      'Discover'
    ),
    (PhosphorIconsLight.headphones, PhosphorIconsFill.headphones, 'My Device'),
    (PhosphorIconsLight.user, PhosphorIconsFill.user, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.canvas,
        border: Border(top: BorderSide(color: p.hairline, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final selected = index == currentIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PhosphorIcon(
                        selected ? item.$2 : item.$1,
                        size: 22,
                        color: selected ? p.ink : p.inkTertiary,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$3,
                        style: TextStyle(
                          fontFamily: RageTheme.fontFamily,
                          fontSize: 10.5,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? p.ink : p.inkTertiary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
