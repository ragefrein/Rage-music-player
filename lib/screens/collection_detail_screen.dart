import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import '../services/audio_provider.dart';
import '../theme/rage_theme.dart';
import '../widgets/editorial_components.dart';
import '../widgets/track_options_sheet.dart';

class CollectionDetailScreen extends StatelessWidget {
  const CollectionDetailScreen.playlist({
    super.key,
    required this.title,
    required this.subtitle,
    required this.songs,
    this.isCustomPlaylist = false,
    this.playlistSeed = 1,
  }) : isAlbum = false;

  const CollectionDetailScreen.album({
    super.key,
    required this.title,
    required this.subtitle,
    required this.songs,
  })  : isAlbum = true,
        isCustomPlaylist = false,
        playlistSeed = 0;

  final String title;
  final String subtitle;
  final List<SongModel> songs;
  final bool isAlbum;
  final bool isCustomPlaylist;
  final int playlistSeed;

  String _totalRuntime() {
    final totalMs = songs.fold<int>(0, (sum, s) => sum + (s.duration ?? 0));
    final mins = totalMs ~/ 60000;
    return mins > 0 ? '$mins min' : '<1 min';
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final p = context.palette;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: PhosphorIcon(
            PhosphorIconsRegular.arrowLeft,
            color: p.ink,
            size: 22,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (isCustomPlaylist)
            IconButton(
              tooltip: 'Delete playlist',
              icon: PhosphorIcon(
                PhosphorIconsRegular.trash,
                color: p.accent,
                size: 21,
              ),
              onPressed: () async {
                await audio.deletePlaylist(title);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (isAlbum)
                        EditorialArtwork(
                          songId: songs.isNotEmpty ? songs.first.id : 0,
                          title: title,
                          size: 136,
                          radius: 10,
                          elevated: true,
                        )
                      else
                        PlaylistCollageArtwork(
                          songs: songs,
                          seed: playlistSeed,
                          size: 136,
                          radius: 10,
                          elevated: true,
                        ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isAlbum ? 'ALBUM' : 'PLAYLIST',
                              style: TextStyle(
                                fontFamily: RageTheme.fontFamily,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                                color: p.accent,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              title,
                              style: Theme.of(context).textTheme.headlineSmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$subtitle · ${_totalRuntime()}',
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
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: p.ink,
                            foregroundColor: p.canvas,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: songs.isEmpty
                              ? null
                              : () => audio.playQueue(songs, startIndex: 0),
                          icon: const PhosphorIcon(
                            PhosphorIconsFill.play,
                            size: 17,
                          ),
                          label: const Text(
                            'Play All',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: p.ink,
                            side: BorderSide(color: p.hairline, width: 1.2),
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: songs.isEmpty
                              ? null
                              : () {
                                  final shuffled = List<SongModel>.from(songs)
                                    ..shuffle();
                                  audio.playQueue(shuffled, startIndex: 0);
                                },
                          icon: const PhosphorIcon(
                            PhosphorIconsRegular.shuffle,
                            size: 18,
                          ),
                          label: const Text(
                            'Shuffle',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: Divider(color: p.hairline, height: 1)),
          if (songs.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'No tracks in this collection yet.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            )
          else
            SliverList.separated(
              itemCount: songs.length,
              separatorBuilder: (_, _) => Padding(
                padding: const EdgeInsets.only(left: 56, right: 20),
                child: Divider(color: p.hairline, height: 1),
              ),
              itemBuilder: (context, index) {
                final song = songs[index];
                final isCurrent = audio.currentSong?.id == song.id;
                return InkWell(
                  onTap: () => audio.playQueue(songs, startIndex: index),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 11, 8, 11),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 28,
                          child: isCurrent
                              ? PhosphorIcon(
                                  PhosphorIconsFill.waveform,
                                  size: 17,
                                  color: p.accent,
                                )
                              : Text(
                                  '${index + 1}'.padLeft(2, '0'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.merge(RageTheme.tabularStyle),
                                ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                song.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color: isCurrent ? p.accent : p.ink,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                song.artist == null ||
                                        song.artist == '<unknown>'
                                    ? 'Unknown Artist'
                                    : song.artist!,
                                style: Theme.of(context).textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        FormatTag(
                          label: audioFormatLabel(song),
                          highlighted: isLosslessSong(song),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatDuration(
                            Duration(milliseconds: song.duration ?? 0),
                          ),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.merge(RageTheme.tabularStyle),
                        ),
                        IconButton(
                          tooltip: 'Track options',
                          icon: PhosphorIcon(
                            PhosphorIconsBold.dotsThreeVertical,
                            size: 19,
                            color: p.inkTertiary,
                          ),
                          onPressed: () =>
                              showTrackOptionsSheet(context, song),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}
