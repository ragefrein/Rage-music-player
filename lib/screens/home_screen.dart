import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import '../services/audio_provider.dart';
import '../theme/rage_theme.dart';
import '../widgets/editorial_components.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenSettings,
    required this.onOpenTracks,
    required this.onOpenPlayer,
    this.onOpenPlaylist,
    this.onOpenAlbum,
  });

  final VoidCallback onOpenSettings;
  final VoidCallback onOpenTracks;
  final VoidCallback onOpenPlayer;
  final void Function(EditorialPlaylist playlist)? onOpenPlaylist;
  final void Function(EditorialAlbum album)? onOpenAlbum;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _sourceDotIndex = 2;

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final p = context.palette;

    final playlists = audio.playlists;
    final albums = audio.albums;
    final activeSong = audio.currentSong ??
        (audio.songs.isNotEmpty ? audio.songs.first : null);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          // 1. Minimalist Swiss Top Bar (Phosphor Light gear + concentric emblem)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(
                    button: true,
                    label: 'Now Playing',
                    child: InkWell(
                      onTap: widget.onOpenPlayer,
                      borderRadius: BorderRadius.circular(24),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Center(
                          child: ConcentricRingIcon(
                            color: p.ink,
                            size: 22,
                            accentDot: audio.isPlaying ? p.accent : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _sourceDotIndex = (_sourceDotIndex + 1) % 5;
                      });
                    },
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(5, (i) {
                          if (i == 2) {
                            return Container(
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: p.ink,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: PhosphorIcon(
                                  PhosphorIconsFill.waveform,
                                  color: p.canvas,
                                  size: 13,
                                ),
                              ),
                            );
                          }
                          final isSelected = i == _sourceDotIndex;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: isSelected ? 6 : 4,
                            height: isSelected ? 6 : 4,
                            decoration: BoxDecoration(
                              color: isSelected ? p.ink : p.inkTertiary,
                              shape: BoxShape.circle,
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    icon: PhosphorIcon(
                      PhosphorIconsLight.gearSix,
                      color: p.ink,
                      size: 24,
                    ),
                    onPressed: widget.onOpenSettings,
                  ),
                ],
              ),
            ),
          ),

          // 2. Active Listening Strip
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 16, 4),
              child: InkWell(
                onTap: activeSong != null
                    ? widget.onOpenPlayer
                    : widget.onOpenTracks,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      if (activeSong != null)
                        EditorialArtwork(
                          songId: activeSong.id,
                          title: activeSong.title,
                          size: 30,
                          radius: 6,
                        )
                      else
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: p.hairline),
                          ),
                          child: Center(
                            child: PhosphorIcon(
                              PhosphorIconsRegular.musicNote,
                              size: 15,
                              color: p.inkSecondary,
                            ),
                          ),
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          activeSong?.title ?? 'No local tracks yet',
                          style: Theme.of(context).textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 10),
                      PhosphorIcon(
                        audio.isPlaying
                            ? PhosphorIconsRegular.broadcast
                            : PhosphorIconsRegular.vinylRecord,
                        size: 15,
                        color: audio.isPlaying ? p.accent : p.inkSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        audio.isPlaying && activeSong != null
                            ? '${audioFormatLabel(activeSong)} · ${formatDuration(audio.position)}'
                            : '${audio.songs.length} tracks ready',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.merge(RageTheme.tabularStyle),
                      ),
                      const SizedBox(width: 4),
                      PhosphorIcon(
                        PhosphorIconsRegular.caretRight,
                        size: 14,
                        color: p.inkSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Permission banner when needed
          if (!audio.hasPermission)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.hairline),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Allow Audio Access',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Grant permission to load your offline FLAC, MP3, and album library.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: p.ink,
                          foregroundColor: p.canvas,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () async {
                          await audio.requestPermission();
                          if (audio.hasPermission) {
                            await audio.fetchSongs();
                          }
                        },
                        child: const Text('Allow'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // 3. Playlist Section (2×2 elevated collage cards + Signal Red ↗)
          SliverToBoxAdapter(
            child: EditorialSectionHeader(
              title: 'Playlist',
              actionTooltip: 'View all tracks & playlists',
              onAction: widget.onOpenTracks,
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 172 + MediaQuery.textScalerOf(context).scale(48),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 4),
                itemCount: playlists.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final playlist = playlists[index];
                  return _PlaylistCard(
                    playlist: playlist,
                    seed: index + 1,
                    onTap: () {
                      if (widget.onOpenPlaylist != null) {
                        widget.onOpenPlaylist!(playlist);
                      } else if (playlist.songs.isNotEmpty) {
                        audio.playQueue(playlist.songs);
                      }
                    },
                  );
                },
              ),
            ),
          ),

          // 4. Albums Section (large elevated editorial covers + Signal Red ↗)
          SliverToBoxAdapter(
            child: EditorialSectionHeader(
              title: 'Albums',
              actionTooltip: 'Browse all albums',
              onAction: widget.onOpenTracks,
            ),
          ),
          if (albums.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.hairline),
                  ),
                  child: Text(
                    audio.isLoadingLibrary
                        ? 'Scanning local albums...'
                        : 'No albums on device yet. Download songs in Discover or add audio files to Music.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: SizedBox(
                height: 180 + MediaQuery.textScalerOf(context).scale(48),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 4),
                  itemCount: albums.length.clamp(0, 12),
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final album = albums[index];
                    return _AlbumCard(
                      album: album,
                      onTap: () {
                        if (widget.onOpenAlbum != null) {
                          widget.onOpenAlbum!(album);
                        } else {
                          audio.playQueue(album.songs);
                        }
                      },
                    );
                  },
                ),
              ),
            ),

          // 5. Below-the-fold Recently Played / Quick Cuts
          if (audio.songs.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: EditorialSectionHeader(
                title: audio.recentlyPlayedSongs.isNotEmpty
                    ? 'Recently Played'
                    : 'Quick Cuts',
                trailingText: '${audio.songs.length} total',
                onAction: widget.onOpenTracks,
              ),
            ),
            SliverList.separated(
              itemCount: (audio.recentlyPlayedSongs.isNotEmpty
                      ? audio.recentlyPlayedSongs
                      : audio.songs)
                  .take(6)
                  .length,
              separatorBuilder: (_, _) => Padding(
                padding: const EdgeInsets.only(left: 78, right: 20),
                child: Divider(color: p.hairline, height: 1),
              ),
              itemBuilder: (context, index) {
                final list = audio.recentlyPlayedSongs.isNotEmpty
                    ? audio.recentlyPlayedSongs
                    : audio.songs;
                final song = list[index];
                final isCurrent = audio.currentSong?.id == song.id;

                return InkWell(
                  onTap: () => audio.playSong(song, fromList: list),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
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
                        const SizedBox(width: 8),
                        FormatTag(
                          label: audioFormatLabel(song),
                          highlighted: isLosslessSong(song),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          formatDuration(
                            Duration(milliseconds: song.duration ?? 0),
                          ),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.merge(RageTheme.tabularStyle),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      ),
    );
  }
}

class _PlaylistCard extends StatelessWidget {
  const _PlaylistCard({
    required this.playlist,
    required this.seed,
    required this.onTap,
  });

  final EditorialPlaylist playlist;
  final int seed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 158,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlaylistCollageArtwork(
              songs: playlist.songs,
              seed: seed,
              size: 158,
              radius: 10,
              elevated: true,
            ),
            const SizedBox(height: 10),
            Text(
              playlist.name,
              style: Theme.of(context).textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              playlist.subtitle,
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
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const _AlbumCard({
    required this.album,
    required this.onTap,
  });

  final EditorialAlbum album;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasLossless = album.songs.any(isLosslessSong);

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 166,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                EditorialArtwork(
                  songId: album.leadSongId,
                  title: album.name,
                  size: 166,
                  radius: 10,
                  elevated: true,
                ),
                if (hasLossless)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        'FLAC',
                        style: TextStyle(
                          fontFamily: RageTheme.fontFamily,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              album.name,
              style: Theme.of(context).textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '${album.artist} · ${album.songs.length} tracks',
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
    );
  }
}
