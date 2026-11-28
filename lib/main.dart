import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/audio_provider.dart';
import 'theme/rage_theme.dart';
import 'screens/home_screen.dart';
import 'screens/audio_screen.dart';
import 'screens/settings_screen.dart';
import 'widgets/mini_player.dart';
import 'widgets/editorial_components.dart';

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
    const outputs = [
      ('Device Speaker', Icons.speaker_outlined),
      ('Wired Headphones', Icons.headphones_outlined),
      ('Bluetooth Audio', Icons.bluetooth_audio_rounded),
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
                    leading: Icon(
                      entry.$2,
                      color: selected ? p.accent : p.ink,
                    ),
                    title: Text(
                      entry.$1,
                      style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                            color: selected ? p.accent : p.ink,
                          ),
                    ),
                    trailing: selected
                        ? Icon(Icons.check_rounded, color: p.accent)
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

  void _openQuickPlayer() {
    final audio = context.read<AudioProvider>();
    final song = audio.currentSong ??
        (audio.songs.isNotEmpty ? audio.songs.first : null);
    if (song == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada lagu untuk diputar.')),
      );
      return;
    }
    if (audio.currentSong == null) {
      audio.playSong(song);
    }
    final p = context.palette;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Consumer<AudioProvider>(
          builder: (ctx, ap, _) {
            final current = ap.currentSong ?? song;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.hairline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 24),
                    EditorialArtwork(
                      songId: current.id,
                      title: current.title,
                      size: 240,
                      radius: 12,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      current.title,
                      style: Theme.of(ctx).textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      current.artist ?? 'Unknown Artist',
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          iconSize: 32,
                          icon: Icon(Icons.skip_previous_rounded, color: p.ink),
                          onPressed: ap.skipPrevious,
                        ),
                        const SizedBox(width: 16),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: p.ink,
                            foregroundColor: p.canvas,
                            shape: const CircleBorder(),
                            padding: const EdgeInsets.all(16),
                          ),
                          onPressed: ap.togglePlayPause,
                          child: Icon(
                            ap.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        IconButton(
                          iconSize: 32,
                          icon: Icon(Icons.skip_next_rounded, color: p.ink),
                          onPressed: ap.skipNext,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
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
        onOpenPlayer: _openQuickPlayer,
      ),
      const AudioScreen(),
      const _PlaceholderTab(title: 'Discover'),
      const AudioScreen(),
      const SettingsScreen(),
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
                onTapOpenPlayer: _openQuickPlayer,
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

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.article_outlined, Icons.article_rounded, 'Tracks'),
    (Icons.search_rounded, Icons.search_rounded, 'Discover'),
    (Icons.headphones_outlined, Icons.headphones_rounded, 'My Device'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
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
                      Icon(
                        selected ? item.$2 : item.$1,
                        size: 22,
                        color: selected ? p.ink : p.inkTertiary,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$3,
                        style: TextStyle(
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

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ),
    );
  }
}
