import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import '../services/audio_provider.dart';
import '../theme/rage_theme.dart';
import 'editorial_components.dart';

Future<void> showTrackOptionsSheet(BuildContext context, SongModel song) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => _TrackOptionsSheet(song: song),
  );
}

Future<void> showAddToPlaylistSheet(BuildContext context, SongModel song) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _AddToPlaylistSheet(song: song),
  );
}

Future<void> showCreatePlaylistDialog(
  BuildContext context, {
  SongModel? initialSong,
}) async {
  final controller = TextEditingController();
  final p = context.palette;

  final name = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: p.canvas,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: p.hairline),
      ),
      title: Text('New Playlist', style: Theme.of(ctx).textTheme.titleLarge),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          hintText: 'e.g. Late Night FLAC',
        ),
        onSubmitted: (val) => Navigator.pop(ctx, val.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text('Cancel', style: TextStyle(color: p.inkSecondary)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: p.ink,
            foregroundColor: p.canvas,
          ),
          onPressed: () => Navigator.pop(ctx, controller.text.trim()),
          child: const Text('Create'),
        ),
      ],
    ),
  );

  if (name != null && name.isNotEmpty && context.mounted) {
    await context
        .read<AudioProvider>()
        .createPlaylist(name, initialSong: initialSong);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Playlist "$name" created')),
      );
    }
  }
}

class _TrackOptionsSheet extends StatelessWidget {
  const _TrackOptionsSheet({required this.song});
  final SongModel song;

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final p = context.palette;
    final fav = audio.isFavorite(song.id);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
            const SizedBox(height: 16),
            Row(
              children: [
                EditorialArtwork(
                  songId: song.id,
                  title: song.title,
                  size: 50,
                  radius: 8,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(width: 8),
                FormatTag(
                  label: audioFormatLabel(song),
                  highlighted: isLosslessSong(song),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Divider(color: p.hairline, height: 1),
            const SizedBox(height: 6),
            _SheetAction(
              icon: PhosphorIconsRegular.queue,
              label: 'Play Next in Queue',
              onTap: () {
                audio.addToQueueNext(song);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('"${song.title}" queued next')),
                );
              },
            ),
            _SheetAction(
              icon: fav ? PhosphorIconsFill.heart : PhosphorIconsRegular.heart,
              iconColor: fav ? p.accent : p.ink,
              label: fav ? 'Remove from Favorites' : 'Add to Favorites',
              onTap: () {
                audio.toggleFavorite(song.id);
                Navigator.pop(context);
              },
            ),
            _SheetAction(
              icon: PhosphorIconsRegular.listPlus,
              label: 'Add to Playlist',
              onTap: () {
                Navigator.pop(context);
                showAddToPlaylistSheet(context, song);
              },
            ),
            _SheetAction(
              icon: PhosphorIconsRegular.info,
              label: 'Track File Details',
              onTap: () {
                Navigator.pop(context);
                _showTrackInfoDialog(context, song);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showTrackInfoDialog(BuildContext context, SongModel song) {
    final p = context.palette;
    final sizeMb = (song.size / (1024 * 1024)).toStringAsFixed(2);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.canvas,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: p.hairline),
        ),
        title: Text('Track Details', style: Theme.of(ctx).textTheme.titleLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow(label: 'Title', value: song.title),
            _InfoRow(
              label: 'Artist',
              value: song.artist == null || song.artist == '<unknown>'
                  ? 'Unknown Artist'
                  : song.artist!,
            ),
            _InfoRow(
              label: 'Album',
              value: song.album == null || song.album == '<unknown>'
                  ? 'Singles & Cuts'
                  : song.album!,
            ),
            _InfoRow(
              label: 'Format',
              value: '${audioFormatLabel(song)} · $sizeMb MB',
            ),
            _InfoRow(
              label: 'Duration',
              value: formatDuration(Duration(milliseconds: song.duration ?? 0)),
            ),
            _InfoRow(label: 'Path', value: song.data),
          ],
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: p.ink,
              foregroundColor: p.canvas,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _AddToPlaylistSheet extends StatelessWidget {
  const _AddToPlaylistSheet({required this.song});
  final SongModel song;

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final p = context.palette;
    final customPlaylists =
        audio.playlists.where((pl) => !pl.isSystem).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add to Playlist',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    showCreatePlaylistDialog(context, initialSong: song);
                  },
                  icon: PhosphorIcon(
                    PhosphorIconsBold.plus,
                    size: 16,
                    color: p.accent,
                  ),
                  label: Text(
                    'New',
                    style: TextStyle(
                      color: p.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (customPlaylists.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'No custom playlists yet. Tap "+ New" to create your first playlist with this track.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              ...customPlaylists.map(
                (pl) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: PlaylistCollageArtwork(
                    songs: pl.songs,
                    seed: pl.name.hashCode,
                    size: 44,
                    radius: 7,
                    elevated: false,
                  ),
                  title: Text(
                    pl.name,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    pl.subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  onTap: () async {
                    await audio.addSongToPlaylist(pl.name, song);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Added to "${pl.name}"')),
                      );
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });

  final PhosphorIconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: PhosphorIcon(icon, color: iconColor ?? p.ink, size: 22),
      title: Text(label, style: Theme.of(context).textTheme.titleSmall),
      onTap: onTap,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: RageTheme.fontFamily,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: p.inkTertiary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: p.ink,
                  fontSize: 13,
                ),
          ),
        ],
      ),
    );
  }
}
