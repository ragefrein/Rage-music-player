import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import '../services/audio_provider.dart';
import '../theme/rage_theme.dart';
import '../widgets/editorial_components.dart';
import '../widgets/track_options_sheet.dart';

class AudioScreen extends StatefulWidget {
  const AudioScreen({super.key});

  @override
  State<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreen> {
  String _selectedFolder = 'All';

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final p = context.palette;

    final folderMap = audio.songsByFolder;
    final folderNames = ['All', ...folderMap.keys.toList()..sort()];
    if (!folderNames.contains(_selectedFolder)) {
      _selectedFolder = 'All';
    }

    final visibleSongs = _selectedFolder == 'All'
        ? audio.songs
        : (folderMap[_selectedFolder] ?? const <SongModel>[]);

    final totalBytes =
        audio.songs.fold<int>(0, (sum, song) => sum + song.size);
    final totalMb = (totalBytes / (1024 * 1024)).toStringAsFixed(0);
    final losslessCount = audio.losslessSongs.length;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Device',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                IconButton(
                  tooltip: 'Rescan storage',
                  icon: PhosphorIcon(
                    PhosphorIconsRegular.arrowsClockwise,
                    color: p.ink,
                    size: 21,
                  ),
                  onPressed: audio.fetchSongs,
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 14),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.hairline, width: 1),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    _SpecCell(
                      label: 'TRACKS',
                      value: '${audio.songs.length}',
                    ),
                    VerticalDivider(color: p.hairline, width: 1),
                    _SpecCell(
                      label: 'LOSSLESS',
                      value: '$losslessCount',
                      accentValue: losslessCount > 0,
                    ),
                    VerticalDivider(color: p.hairline, width: 1),
                    _SpecCell(
                      label: 'FOLDERS',
                      value: '${folderMap.length}',
                    ),
                    VerticalDivider(color: p.hairline, width: 1),
                    _SpecCell(
                      label: 'SIZE',
                      value: '$totalMb MB',
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (folderNames.length > 1)
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: folderNames.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final folder = folderNames[index];
                  final selected = folder == _selectedFolder;
                  final count = folder == 'All'
                      ? audio.songs.length
                      : (folderMap[folder]?.length ?? 0);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedFolder = folder),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? p.activePill : p.chipBackground,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        '$folder ($count)',
                        style: TextStyle(
                          fontFamily: RageTheme.fontFamily,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: selected ? p.onActivePill : p.ink,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 12),
          Divider(color: p.hairline, height: 1),

          Expanded(
            child: _buildDeviceList(context, audio, visibleSongs),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceList(
    BuildContext context,
    AudioProvider audio,
    List<SongModel> songs,
  ) {
    final p = context.palette;

    if (!audio.hasPermission) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PhosphorIcon(
                PhosphorIconsLight.hardDrives,
                size: 42,
                color: p.inkTertiary,
              ),
              const SizedBox(height: 12),
              Text(
                'Allow Storage Permission',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Enable audio permission to inspect local folders and FLAC/MP3 files.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: p.ink,
                  foregroundColor: p.canvas,
                ),
                onPressed: () async {
                  await audio.requestPermission();
                  if (audio.hasPermission) await audio.fetchSongs();
                },
                child: const Text('Grant Access'),
              ),
            ],
          ),
        ),
      );
    }

    if (songs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No local audio files found in this folder.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: songs.length,
      separatorBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(left: 78, right: 20),
        child: Divider(color: p.hairline, height: 1),
      ),
      itemBuilder: (context, index) {
        final song = songs[index];
        final isCurrent = audio.currentSong?.id == song.id;
        final sizeMb = (song.size / (1024 * 1024)).toStringAsFixed(1);

        return InkWell(
          onTap: () => audio.playQueue(songs, startIndex: index),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 8, 10),
            child: Row(
              children: [
                EditorialArtwork(
                  songId: song.id,
                  title: song.title,
                  size: 46,
                  radius: 7,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: isCurrent ? p.accent : p.ink,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${song.artist == null || song.artist == '<unknown>' ? 'Unknown Artist' : song.artist!} · $sizeMb MB',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.merge(RageTheme.tabularStyle),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FormatTag(
                  label: audioFormatLabel(song),
                  highlighted: isLosslessSong(song),
                ),
                IconButton(
                  tooltip: 'Track options',
                  icon: PhosphorIcon(
                    PhosphorIconsBold.dotsThreeVertical,
                    color: p.inkTertiary,
                    size: 19,
                  ),
                  onPressed: () => showTrackOptionsSheet(context, song),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SpecCell extends StatelessWidget {
  const _SpecCell({
    required this.label,
    required this.value,
    this.accentValue = false,
  });

  final String label;
  final String value;
  final bool accentValue;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: RageTheme.fontFamily,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: accentValue ? p.accent : p.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontFamily: RageTheme.fontFamily,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: p.inkTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
