import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import '../services/audio_provider.dart';
import '../theme/rage_theme.dart';
import '../widgets/editorial_components.dart';
import '../widgets/track_options_sheet.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({
    super.key,
    required this.onOpenOutput,
  });

  final VoidCallback onOpenOutput;

  static Future<void> open(
    BuildContext context, {
    required VoidCallback onOpenOutput,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => NowPlayingScreen(onOpenOutput: onOpenOutput),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          );
        },
      ),
    );
  }

  void _openQueueSheet(BuildContext context) {
    final p = context.palette;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (ctx, scrollController) {
            return Consumer<AudioProvider>(
              builder: (ctx, audio, _) {
                final queue = audio.queue;
                return SafeArea(
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: p.hairline,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Up Next',
                              style: Theme.of(ctx).textTheme.headlineSmall,
                            ),
                            Text(
                              '${queue.length} tracks',
                              style: Theme.of(ctx)
                                  .textTheme
                                  .labelMedium
                                  ?.merge(RageTheme.tabularStyle),
                            ),
                          ],
                        ),
                      ),
                      Divider(color: p.hairline, height: 1),
                      Expanded(
                        child: queue.isEmpty
                            ? Center(
                                child: Text(
                                  'Queue is empty',
                                  style: Theme.of(ctx).textTheme.bodySmall,
                                ),
                              )
                            : ListView.separated(
                                controller: scrollController,
                                itemCount: queue.length,
                                separatorBuilder: (_, _) => Padding(
                                  padding: const EdgeInsets.only(
                                    left: 74,
                                    right: 20,
                                  ),
                                  child: Divider(color: p.hairline, height: 1),
                                ),
                                itemBuilder: (ctx, index) {
                                  final item = queue[index];
                                  final isCurrent =
                                      index == audio.currentIndex;
                                  return InkWell(
                                    onTap: () => audio.playQueue(
                                      queue,
                                      startIndex: index,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          EditorialArtwork(
                                            songId: item.id,
                                            title: item.title,
                                            size: 44,
                                            radius: 6,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.title,
                                                  style: Theme.of(ctx)
                                                      .textTheme
                                                      .titleSmall
                                                      ?.copyWith(
                                                        color: isCurrent
                                                            ? p.accent
                                                            : p.ink,
                                                      ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  item.artist == null ||
                                                          item.artist ==
                                                              '<unknown>'
                                                      ? 'Unknown Artist'
                                                      : item.artist!,
                                                  style: Theme.of(ctx)
                                                      .textTheme
                                                      .bodySmall,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (isCurrent)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                right: 6,
                                              ),
                                              child: Icon(
                                                Icons.graphic_eq_rounded,
                                                color: p.accent,
                                                size: 20,
                                              ),
                                            )
                                          else
                                            IconButton(
                                              tooltip: 'Remove from queue',
                                              icon: Icon(
                                                Icons.close_rounded,
                                                size: 18,
                                                color: p.inkTertiary,
                                              ),
                                              onPressed: () =>
                                                  audio.removeFromQueue(index),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final p = context.palette;
    final song = audio.currentSong ??
        (audio.songs.isNotEmpty ? audio.songs.first : null);

    if (song == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(
            'No track selected',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final size = MediaQuery.sizeOf(context);
    final artSize = math.min(size.width - 48, 336.0);
    final isFav = audio.isFavorite(song.id);
    final durationMs = math.max(
      audio.duration.inMilliseconds,
      song.duration ?? 1,
    );
    final positionMs = audio.position.inMilliseconds.clamp(0, durationMs);
    final artistLabel = song.artist == null || song.artist == '<unknown>'
        ? 'Unknown Artist'
        : song.artist!;

    return Scaffold(
      backgroundColor: p.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // Top editorial header
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      tooltip: 'Collapse player',
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: p.ink,
                        size: 28,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Column(
                      children: [
                        Text(
                          'NOW PLAYING',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                            color: p.inkTertiary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        FormatTag(
                          label: audioFormatLabel(song),
                          highlighted: isLosslessSong(song),
                        ),
                      ],
                    ),
                    IconButton(
                      tooltip: 'Track options',
                      icon: Icon(
                        Icons.more_horiz_rounded,
                        color: p.ink,
                        size: 24,
                      ),
                      onPressed: () => showTrackOptionsSheet(context, song),
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 2),

              // Square editorial record sleeve with subtle breathing motion on Play/Pause
              AnimatedScale(
                scale: audio.isPlaying ? 1.0 : 0.94,
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutExpo,
                child: EditorialArtwork(
                  songId: song.id,
                  title: song.title,
                  size: artSize,
                  radius: 12,
                ),
              ),

              const Spacer(flex: 2),

              // Title, Artist & Favorite Heart
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song.title,
                          style: Theme.of(context).textTheme.headlineSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          artistLabel,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: p.inkSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: isFav ? 'Remove favorite' : 'Add to favorites',
                    icon: Icon(
                      isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFav ? p.accent : p.ink,
                      size: 26,
                    ),
                    onPressed: () => audio.toggleFavorite(song.id),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Crisp thin seekbar + tabular timestamps
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2.5,
                  activeTrackColor: p.accent,
                  inactiveTrackColor: p.hairline,
                  thumbColor: p.ink,
                  overlayColor: p.accent.withValues(alpha: 0.14),
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 16,
                  ),
                  trackShape: const RectangularSliderTrackShape(),
                ),
                child: Slider(
                  value: positionMs.toDouble(),
                  min: 0,
                  max: durationMs.toDouble(),
                  onChanged: (value) {
                    audio.seek(Duration(milliseconds: value.round()));
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatDuration(Duration(milliseconds: positionMs)),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.merge(RageTheme.tabularStyle),
                  ),
                  Text(
                    formatDuration(Duration(milliseconds: durationMs)),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.merge(RageTheme.tabularStyle),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Transport Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _TransportToggle(
                    tooltip: 'Shuffle',
                    icon: Icons.shuffle_rounded,
                    active: audio.isShuffle,
                    onTap: audio.toggleShuffle,
                  ),
                  IconButton(
                    tooltip: 'Previous track',
                    iconSize: 34,
                    icon: Icon(Icons.skip_previous_rounded, color: p.ink),
                    onPressed: audio.skipPrevious,
                  ),
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.ink,
                        foregroundColor: p.canvas,
                        shape: const CircleBorder(),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: audio.togglePlayPause,
                      child: Icon(
                        audio.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 36,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next track',
                    iconSize: 34,
                    icon: Icon(Icons.skip_next_rounded, color: p.ink),
                    onPressed: audio.skipNext,
                  ),
                  _TransportToggle(
                    tooltip: 'Repeat mode',
                    icon: audio.loopMode == LoopMode.one
                        ? Icons.repeat_one_rounded
                        : Icons.repeat_rounded,
                    active: audio.loopMode != LoopMode.off,
                    onTap: audio.cycleLoopMode,
                  ),
                ],
              ),

              const Spacer(flex: 1),

              // Utility strip: Audio Output · Add to Playlist · Up Next Queue
              Divider(color: p.hairline, height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: onOpenOutput,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.podcasts_rounded,
                              size: 18,
                              color: p.inkSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              audio.outputDevice,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Add to playlist',
                          icon: Icon(
                            Icons.playlist_add_rounded,
                            color: p.ink,
                            size: 22,
                          ),
                          onPressed: () =>
                              showAddToPlaylistSheet(context, song),
                        ),
                        IconButton(
                          tooltip: 'Open queue',
                          icon: Icon(
                            Icons.queue_music_rounded,
                            color: p.ink,
                            size: 22,
                          ),
                          onPressed: () => _openQueueSheet(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TransportToggle extends StatelessWidget {
  const _TransportToggle({
    required this.tooltip,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 22,
            color: active ? p.accent : p.inkSecondary,
          ),
          const SizedBox(height: 3),
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: active ? p.accent : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
