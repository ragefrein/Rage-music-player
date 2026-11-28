import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import '../services/audio_provider.dart';
import '../theme/rage_theme.dart';
import '../widgets/editorial_components.dart';
import '../widgets/track_options_sheet.dart';

enum _TrackFilter { all, recent, favorites, lossless }

class TracksScreen extends StatefulWidget {
  const TracksScreen({super.key});

  @override
  State<TracksScreen> createState() => _TracksScreenState();
}

class _TracksScreenState extends State<TracksScreen> {
  final TextEditingController _filterController = TextEditingController();
  String _query = '';
  _TrackFilter _activeFilter = _TrackFilter.all;

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  List<SongModel> _filteredSongs(AudioProvider audio) {
    List<SongModel> list;
    switch (_activeFilter) {
      case _TrackFilter.all:
        list = List<SongModel>.from(audio.songs);
      case _TrackFilter.recent:
        list = List<SongModel>.from(audio.songs)
          ..sort((a, b) => (b.dateAdded ?? 0).compareTo(a.dateAdded ?? 0));
      case _TrackFilter.favorites:
        list = audio.favoriteSongs;
      case _TrackFilter.lossless:
        list = audio.losslessSongs;
    }

    if (_query.trim().isNotEmpty) {
      final q = _query.trim().toLowerCase();
      list = list.where((s) {
        final title = s.title.toLowerCase();
        final artist = (s.artist ?? '').toLowerCase();
        final album = (s.album ?? '').toLowerCase();
        return title.contains(q) || artist.contains(q) || album.contains(q);
      }).toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioProvider>();
    final p = context.palette;
    final songs = _filteredSongs(audio);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 10, 8),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        'Tracks',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${songs.length}',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(color: p.inkSecondary)
                            .merge(RageTheme.tabularStyle),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Create playlist',
                  icon: PhosphorIcon(
                    PhosphorIconsRegular.listPlus,
                    color: p.ink,
                    size: 22,
                  ),
                  onPressed: () => showCreatePlaylistDialog(context),
                ),
                IconButton(
                  tooltip: 'Rescan library',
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

          // Filter search input
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: TextField(
              controller: _filterController,
              onChanged: (val) => setState(() => _query = val),
              decoration: InputDecoration(
                hintText: 'Filter title, artist, or album...',
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(13),
                  child: PhosphorIcon(
                    PhosphorIconsRegular.magnifyingGlass,
                    color: p.inkSecondary,
                    size: 19,
                  ),
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear filter',
                        icon: PhosphorIcon(
                          PhosphorIconsRegular.x,
                          color: p.inkSecondary,
                          size: 17,
                        ),
                        onPressed: () {
                          _filterController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Monochrome filter chips
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _FilterPill(
                  label: 'All',
                  selected: _activeFilter == _TrackFilter.all,
                  onTap: () => setState(() => _activeFilter = _TrackFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Recently Added',
                  selected: _activeFilter == _TrackFilter.recent,
                  onTap: () =>
                      setState(() => _activeFilter = _TrackFilter.recent),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Favorites (${audio.favoriteSongs.length})',
                  selected: _activeFilter == _TrackFilter.favorites,
                  onTap: () =>
                      setState(() => _activeFilter = _TrackFilter.favorites),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Lossless (${audio.losslessSongs.length})',
                  selected: _activeFilter == _TrackFilter.lossless,
                  onTap: () =>
                      setState(() => _activeFilter = _TrackFilter.lossless),
                ),
              ],
            ),
          ),

          // Quick Play / Shuffle bar
          if (songs.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.ink,
                        foregroundColor: p.canvas,
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => audio.playQueue(songs, startIndex: 0),
                      icon: PhosphorIcon(
                        PhosphorIconsFill.play,
                        color: p.canvas,
                        size: 16,
                      ),
                      label: const Text(
                        'Play All',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.ink,
                        side: BorderSide(color: p.hairline, width: 1.1),
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        final shuffled = List<SongModel>.from(songs)..shuffle();
                        audio.playQueue(shuffled, startIndex: 0);
                      },
                      icon: PhosphorIcon(
                        PhosphorIconsRegular.shuffle,
                        color: p.ink,
                        size: 17,
                      ),
                      label: const Text(
                        'Shuffle',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox(height: 12),

          Divider(color: p.hairline, height: 1),

          Expanded(
            child: _buildListBody(context, audio, songs),
          ),
        ],
      ),
    );
  }

  Widget _buildListBody(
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
                PhosphorIconsLight.folderDashed,
                size: 42,
                color: p.inkTertiary,
              ),
              const SizedBox(height: 12),
              Text(
                'Storage Access Needed',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Allow audio access so Rage Music can load your local library.',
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
                child: const Text('Grant Permission'),
              ),
            ],
          ),
        ),
      );
    }

    if (audio.isLoadingLibrary && songs.isEmpty) {
      return Center(child: CircularProgressIndicator(color: p.ink));
    }

    if (songs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            _query.isNotEmpty
                ? 'No tracks matching "$_query".'
                : 'No tracks in this view yet.',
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
        padding: const EdgeInsets.only(left: 80, right: 20),
        child: Divider(color: p.hairline, height: 1),
      ),
      itemBuilder: (context, index) {
        final song = songs[index];
        final isCurrent = audio.currentSong?.id == song.id;

        return InkWell(
          onTap: () => audio.playQueue(songs, startIndex: index),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 6, 10),
            child: Row(
              children: [
                EditorialArtwork(
                  songId: song.id,
                  title: song.title,
                  size: 48,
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
                if (isCurrent)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: PhosphorIcon(
                      PhosphorIconsFill.waveform,
                      size: 18,
                      color: p.accent,
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FormatTag(
                      label: audioFormatLabel(song),
                      highlighted: isLosslessSong(song),
                    ),
                  ),
                Text(
                  formatDuration(Duration(milliseconds: song.duration ?? 0)),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.merge(RageTheme.tabularStyle),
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.activePill : p.chipBackground,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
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
  }
}
