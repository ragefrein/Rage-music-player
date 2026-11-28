import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_provider.dart';
import '../theme/rage_theme.dart';
import 'editorial_components.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({
    super.key,
    required this.onTapOpenPlayer,
    required this.onTapOutput,
  });

  final VoidCallback onTapOpenPlayer;
  final VoidCallback onTapOutput;

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final song = audio.currentSong ??
        (audio.songs.isNotEmpty ? audio.songs.first : null);

    if (song == null) {
      return const SizedBox.shrink();
    }

    final p = context.palette;
    final hasActiveSong = audio.currentSong != null;

    return Material(
      color: p.canvas,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top hairline progress bar (Signal Red on active playback)
          SizedBox(
            height: 2,
            width: double.infinity,
            child: Stack(
              children: [
                Container(color: p.hairline),
                if (hasActiveSong)
                  FractionallySizedBox(
                    widthFactor: audio.progress,
                    alignment: Alignment.centerLeft,
                    child: Container(color: p.accent),
                  ),
              ],
            ),
          ),
          InkWell(
            onTap: onTapOpenPlayer,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
              child: Row(
                children: [
                  EditorialArtwork(
                    songId: song.id,
                    title: song.title,
                    size: 44,
                    radius: 6,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          song.title,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          song.artist == null || song.artist == '<unknown>'
                              ? 'Unknown Artist'
                              : song.artist!,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Audio Output',
                    icon: Icon(
                      Icons.podcasts_rounded,
                      color: p.ink,
                      size: 22,
                    ),
                    onPressed: onTapOutput,
                  ),
                  IconButton(
                    tooltip: audio.isPlaying ? 'Pause' : 'Play',
                    icon: Icon(
                      audio.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: p.ink,
                      size: 30,
                    ),
                    onPressed: () {
                      if (!hasActiveSong) {
                        audio.playSong(song);
                      } else {
                        audio.togglePlayPause();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
