import 'dart:async';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart' as yt;
import '../services/audio_provider.dart';
import '../services/youtube_service.dart';
import '../theme/rage_theme.dart';
import '../widgets/editorial_components.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  final YoutubeService _ytService = YoutubeService();

  bool _isSearching = false;
  bool _isLoadingSearch = false;
  bool _isLoadingTrending = true;
  Timer? _debounce;

  List<yt.Video> _searchResults = [];
  List<yt.Video> _trendingVideos = [];
  final Map<String, double> _downloadProgress = {};

  static const _quickGenres = [
    'Indie Acoustic',
    'Lo-Fi Beats',
    'Live Session',
    'Jazz Instrumental',
    'Electronic',
  ];

  @override
  void initState() {
    super.initState();
    _fetchTrending();
  }

  Future<void> _fetchTrending() async {
    setState(() => _isLoadingTrending = true);
    final results =
        await _ytService.searchSongs('Official Music Audio Trending');
    if (mounted) {
      setState(() {
        _trendingVideos = results;
        _isLoadingTrending = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    if (query.trim().isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
        _isLoadingSearch = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _isLoadingSearch = true;
    });

    _debounce = Timer(const Duration(milliseconds: 650), () async {
      final results = await _ytService.searchSongs(query.trim());
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isLoadingSearch = false;
        });
      }
    });
  }

  void _applyQuickQuery(String query) {
    _searchController.text = query;
    _onSearchChanged(query);
  }

  Future<void> _downloadVideo(yt.Video video) async {
    if (_downloadProgress.containsKey(video.id.value)) return;
    setState(() {
      _downloadProgress[video.id.value] = 0.02;
    });

    try {
      await _ytService.downloadAudio(video, (progress) {
        if (mounted) {
          setState(() {
            _downloadProgress[video.id.value] = progress.clamp(0.02, 1.0);
          });
        }
      });

      if (mounted) {
        setState(() {
          _downloadProgress.remove(video.id.value);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${video.title}" saved to RageMusic')),
        );
        context.read<AudioProvider>().fetchSongs();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloadProgress.remove(video.id.value);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    _ytService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: Text(
              'Discover',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search songs, artists, or live sessions...',
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(13),
                  child: PhosphorIcon(
                    PhosphorIconsRegular.magnifyingGlass,
                    color: p.inkSecondary,
                    size: 19,
                  ),
                ),
                suffixIcon: _isSearching
                    ? IconButton(
                        tooltip: 'Clear search',
                        icon: PhosphorIcon(
                          PhosphorIconsRegular.x,
                          color: p.inkSecondary,
                          size: 17,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                          FocusScope.of(context).unfocus();
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _quickGenres.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final genre = _quickGenres[index];
                final active =
                    _searchController.text.trim().toLowerCase() ==
                        genre.toLowerCase();
                return GestureDetector(
                  onTap: () => _applyQuickQuery(genre),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? p.activePill : p.chipBackground,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      genre,
                      style: TextStyle(
                        fontFamily: RageTheme.fontFamily,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: active ? p.onActivePill : p.ink,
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
            child: _isSearching
                ? _buildSearchResults(context)
                : _buildTrendingFeed(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context) {
    final p = context.palette;

    if (_isLoadingSearch) {
      return Center(child: CircularProgressIndicator(color: p.ink));
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No results for "${_searchController.text.trim()}".',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: _searchResults.length,
      separatorBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(left: 84, right: 20),
        child: Divider(color: p.hairline, height: 1),
      ),
      itemBuilder: (context, index) => _buildVideoRow(
        context,
        _searchResults[index],
      ),
    );
  }

  Widget _buildTrendingFeed(BuildContext context) {
    final p = context.palette;
    final brightness = Theme.of(context).brightness;

    if (_isLoadingTrending) {
      return Center(child: CircularProgressIndicator(color: p.ink));
    }

    if (_trendingVideos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Could not load trending catalog.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _fetchTrending,
                style: OutlinedButton.styleFrom(
                  foregroundColor: p.ink,
                  side: BorderSide(color: p.hairline),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final featured = _trendingVideos.take(6).toList();
    final rest = _trendingVideos.skip(6).toList();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: EditorialSectionHeader(
            title: 'Trending Now',
            onAction: _fetchTrending,
            actionTooltip: 'Refresh trending',
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 174 + MediaQuery.textScalerOf(context).scale(48),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 4),
              itemCount: featured.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final video = featured[index];
                final progress = _downloadProgress[video.id.value];
                return SizedBox(
                  width: 160,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 160,
                            height: 160,
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: p.hairline,
                                width: 0.75,
                              ),
                              boxShadow: RageTheme.artworkShadow(brightness),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.network(
                              video.thumbnails.highResUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Center(
                                child: PhosphorIcon(
                                  PhosphorIconsLight.musicNotesSimple,
                                  color: p.inkTertiary,
                                  size: 32,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 8,
                            bottom: 8,
                            child: Material(
                              color: p.canvas.withValues(alpha: 0.94),
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => _downloadVideo(video),
                                child: SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: Center(
                                    child: progress != null
                                        ? SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              value: progress,
                                              strokeWidth: 2.2,
                                              color: p.accent,
                                            ),
                                          )
                                        : PhosphorIcon(
                                            PhosphorIconsBold.downloadSimple,
                                            size: 17,
                                            color: p.ink,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        video.title,
                        style: Theme.of(context).textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        video.author,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        if (rest.isNotEmpty) ...[
          const SliverToBoxAdapter(
            child: EditorialSectionHeader(title: 'Recommended Cuts'),
          ),
          SliverList.separated(
            itemCount: rest.length,
            separatorBuilder: (_, _) => Padding(
              padding: const EdgeInsets.only(left: 84, right: 20),
              child: Divider(color: p.hairline, height: 1),
            ),
            itemBuilder: (context, index) =>
                _buildVideoRow(context, rest[index]),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _buildVideoRow(BuildContext context, yt.Video video) {
    final p = context.palette;
    final progress = _downloadProgress[video.id.value];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: p.hairline, width: 0.75),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.network(
              video.thumbnails.lowResUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Center(
                child: PhosphorIcon(
                  PhosphorIconsLight.musicNotesSimple,
                  color: p.inkTertiary,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  video.duration != null
                      ? '${video.author} · ${formatDuration(video.duration)}'
                      : video.author,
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
          if (progress != null)
            SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 2.2,
                    color: p.accent,
                  ),
                ),
              ),
            )
          else
            IconButton(
              tooltip: 'Download audio',
              icon: PhosphorIcon(
                PhosphorIconsRegular.downloadSimple,
                color: p.ink,
                size: 21,
              ),
              onPressed: () => _downloadVideo(video),
            ),
        ],
      ),
    );
  }
}
