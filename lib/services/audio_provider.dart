import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../widgets/editorial_components.dart';

class EditorialPlaylist {
  const EditorialPlaylist({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.songs,
    this.isSystem = false,
  });

  final String id;
  final String name;
  final String subtitle;
  final List<SongModel> songs;
  final bool isSystem;
}

class EditorialAlbum {
  const EditorialAlbum({
    required this.name,
    required this.artist,
    required this.songs,
  });

  final String name;
  final String artist;
  final List<SongModel> songs;

  int get leadSongId => songs.isNotEmpty ? songs.first.id : 0;
}

class AudioProvider with ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final OnAudioQuery _audioQuery = OnAudioQuery();

  List<SongModel> _songs = [];
  List<SongModel> get songs => _songs;

  List<SongModel> _queue = [];
  List<SongModel> get queue => List.unmodifiable(_queue);

  int _currentIndex = -1;
  int get currentIndex => _currentIndex;

  SongModel? _currentSong;
  SongModel? get currentSong => _currentSong;

  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  bool _isLoadingLibrary = false;
  bool get isLoadingLibrary => _isLoadingLibrary;

  bool _hasPermission = false;
  bool get hasPermission => _hasPermission;

  bool _isShuffle = false;
  bool get isShuffle => _isShuffle;

  LoopMode _loopMode = LoopMode.off;
  LoopMode get loopMode => _loopMode;

  Duration _position = Duration.zero;
  Duration get position => _position;

  Duration _duration = Duration.zero;
  Duration get duration => _duration;

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  String _outputDevice = 'Device Speaker';
  String get outputDevice => _outputDevice;

  // Favorites & Custom Playlists & Recent history (persisted in app docs JSON)
  final Set<int> _favoriteIds = {};
  final List<int> _recentIds = [];
  final Map<String, List<int>> _customPlaylistMap = {};

  // Equalizer state (5 bands: 60Hz, 230Hz, 910Hz, 3.6kHz, 14kHz in dB -12..+12)
  String _eqPreset = 'Flat';
  String get eqPreset => _eqPreset;
  List<double> _eqBands = [0, 0, 0, 0, 0];
  List<double> get eqBands => List.unmodifiable(_eqBands);
  bool _eqEnabled = false;
  bool get eqEnabled => _eqEnabled;

  StreamSubscription<bool>? _playingSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<PlayerState>? _playerStateSub;

  double get progress {
    if (_duration.inMilliseconds <= 0) return 0;
    return (_position.inMilliseconds / _duration.inMilliseconds)
        .clamp(0.0, 1.0);
  }

  List<SongModel> get favoriteSongs =>
      _songs.where((s) => _favoriteIds.contains(s.id)).toList();

  List<SongModel> get recentlyPlayedSongs {
    final byId = {for (final s in _songs) s.id: s};
    return _recentIds
        .map((id) => byId[id])
        .whereType<SongModel>()
        .toList();
  }

  List<SongModel> get losslessSongs =>
      _songs.where(isLosslessSong).toList();

  bool isFavorite(int songId) => _favoriteIds.contains(songId);

  List<EditorialPlaylist> get playlists {
    final list = <EditorialPlaylist>[];

    // 1. My Favorites (always shown first to match reference hierarchy)
    final favs = favoriteSongs;
    list.add(
      EditorialPlaylist(
        id: 'sys_favorites',
        name: 'My Favorites',
        subtitle: '${favs.length} Tracks',
        songs: favs.isNotEmpty ? favs : _songs.take(12).toList(),
        isSystem: true,
      ),
    );

    // 2. Recently Added
    final sortedRecent = List<SongModel>.from(_songs)
      ..sort((a, b) => (b.dateAdded ?? 0).compareTo(a.dateAdded ?? 0));
    list.add(
      EditorialPlaylist(
        id: 'sys_recent',
        name: 'Recently Added',
        subtitle: '${sortedRecent.length} Tracks',
        songs: sortedRecent.take(40).toList(),
        isSystem: true,
      ),
    );

    // 3. Lossless / Hi-Res or Heavy Rotation
    final lossless = losslessSongs;
    if (lossless.isNotEmpty) {
      list.add(
        EditorialPlaylist(
          id: 'sys_lossless',
          name: 'Lossless FLAC',
          subtitle: '${lossless.length} Tracks',
          songs: lossless,
          isSystem: true,
        ),
      );
    } else if (_songs.length > 4) {
      final mix = List<SongModel>.from(_songs.reversed).take(25).toList();
      list.add(
        EditorialPlaylist(
          id: 'sys_mix',
          name: 'Late Night Mix',
          subtitle: '${mix.length} Tracks',
          songs: mix,
          isSystem: true,
        ),
      );
    }

    // 4. Custom user playlists
    final byId = {for (final s in _songs) s.id: s};
    _customPlaylistMap.forEach((name, ids) {
      final tracks =
          ids.map((id) => byId[id]).whereType<SongModel>().toList();
      list.add(
        EditorialPlaylist(
          id: 'usr_$name',
          name: name,
          subtitle: '${tracks.length} Tracks',
          songs: tracks,
          isSystem: false,
        ),
      );
    });

    return list;
  }

  List<EditorialAlbum> get albums {
    final grouped = <String, List<SongModel>>{};
    for (final song in _songs) {
      final albumName = (song.album == null ||
              song.album!.trim().isEmpty ||
              song.album == '<unknown>')
          ? 'Singles & Cuts'
          : song.album!.trim();
      grouped.putIfAbsent(albumName, () => []).add(song);
    }
    final result = grouped.entries.map((entry) {
      final firstArtist = entry.value.first.artist;
      final artistLabel = (firstArtist == null ||
              firstArtist.trim().isEmpty ||
              firstArtist == '<unknown>')
          ? 'Various Artists'
          : firstArtist.trim();
      return EditorialAlbum(
        name: entry.key,
        artist: artistLabel,
        songs: entry.value,
      );
    }).toList();

    result.sort((a, b) => b.songs.length.compareTo(a.songs.length));
    return result;
  }

  Map<String, List<SongModel>> get songsByFolder {
    final map = <String, List<SongModel>>{};
    for (final song in _songs) {
      final parts = song.data.split('/');
      final folder = parts.length >= 2 ? parts[parts.length - 2] : 'Storage';
      map.putIfAbsent(folder, () => []).add(song);
    }
    return map;
  }

  AudioProvider() {
    _playingSub = _audioPlayer.playingStream.listen((playing) {
      _isPlaying = playing;
      notifyListeners();
    });
    _positionSub = _audioPlayer.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    });
    _durationSub = _audioPlayer.durationStream.listen((dur) {
      if (dur != null) {
        _duration = dur;
        notifyListeners();
      }
    });
    _playerStateSub = _audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _handleTrackCompleted();
      }
    });
  }

  Future<void> init() async {
    await _loadPersistedState();
    await requestPermission();
    if (_hasPermission) {
      await fetchSongs();
    }
  }

  Future<File> _stateFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/rage_music_state.json');
  }

  Future<void> _loadPersistedState() async {
    try {
      final file = await _stateFile();
      if (!await file.exists()) return;
      final raw = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final dark = raw['darkMode'] as bool? ?? false;
      _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
      _eqPreset = raw['eqPreset'] as String? ?? 'Flat';
      _eqEnabled = raw['eqEnabled'] as bool? ?? false;
      if (raw['eqBands'] is List) {
        final bands = (raw['eqBands'] as List)
            .map((e) => (e as num).toDouble())
            .toList();
        if (bands.length == 5) _eqBands = bands;
      }
      if (raw['favorites'] is List) {
        _favoriteIds
          ..clear()
          ..addAll((raw['favorites'] as List).map((e) => (e as num).toInt()));
      }
      if (raw['recent'] is List) {
        _recentIds
          ..clear()
          ..addAll((raw['recent'] as List).map((e) => (e as num).toInt()));
      }
      if (raw['playlists'] is Map) {
        _customPlaylistMap.clear();
        (raw['playlists'] as Map).forEach((k, v) {
          if (v is List) {
            _customPlaylistMap[k.toString()] =
                v.map((e) => (e as num).toInt()).toList();
          }
        });
      }
      notifyListeners();
    } catch (e) {
      debugPrint('State load skipped: $e');
    }
  }

  Future<void> _savePersistedState() async {
    try {
      final file = await _stateFile();
      final payload = {
        'darkMode': _themeMode == ThemeMode.dark,
        'eqPreset': _eqPreset,
        'eqEnabled': _eqEnabled,
        'eqBands': _eqBands,
        'favorites': _favoriteIds.toList(),
        'recent': _recentIds.take(30).toList(),
        'playlists': _customPlaylistMap,
      };
      await file.writeAsString(jsonEncode(payload));
    } catch (e) {
      debugPrint('State save skipped: $e');
    }
  }

  Future<void> setDarkMode(bool enabled) async {
    _themeMode = enabled ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await _savePersistedState();
  }

  void setOutputDevice(String label) {
    _outputDevice = label;
    notifyListeners();
  }

  Future<void> setEqEnabled(bool enabled) async {
    _eqEnabled = enabled;
    notifyListeners();
    await _savePersistedState();
  }

  Future<void> setEqPreset(String preset, List<double> bands) async {
    _eqPreset = preset;
    _eqBands = List<double>.from(bands);
    _eqEnabled = true;
    notifyListeners();
    await _savePersistedState();
  }

  Future<void> setEqBand(int index, double value) async {
    if (index < 0 || index >= _eqBands.length) return;
    _eqBands[index] = value;
    _eqPreset = 'Custom';
    _eqEnabled = true;
    notifyListeners();
    await _savePersistedState();
  }

  Future<void> requestPermission() async {
    var status = await Permission.audio.status;
    if (status.isDenied) {
      status = await Permission.audio.request();
    }

    if (status.isGranted) {
      _hasPermission = true;
    } else {
      var storageStatus = await Permission.storage.status;
      if (storageStatus.isDenied) {
        storageStatus = await Permission.storage.request();
      }
      _hasPermission = storageStatus.isGranted;
    }
    notifyListeners();
  }

  Future<void> fetchSongs() async {
    _isLoadingLibrary = true;
    notifyListeners();
    try {
      _songs = await _audioQuery.querySongs(
        sortType: SongSortType.TITLE,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );
      if (_queue.isEmpty && _songs.isNotEmpty) {
        _queue = List<SongModel>.from(_songs);
      }
    } catch (e) {
      debugPrint('Error querying songs: $e');
    } finally {
      _isLoadingLibrary = false;
      notifyListeners();
    }
  }

  Future<void> playSong(SongModel song, {List<SongModel>? fromList}) async {
    final source = (fromList != null && fromList.isNotEmpty)
        ? List<SongModel>.from(fromList)
        : (_songs.isNotEmpty ? List<SongModel>.from(_songs) : [song]);
    final idx = source.indexWhere((s) => s.id == song.id);
    _queue = source;
    _currentIndex = idx >= 0 ? idx : 0;
    await _playCurrentAtIndex();
  }

  Future<void> playQueue(List<SongModel> songs, {int startIndex = 0}) async {
    if (songs.isEmpty) return;
    _queue = List<SongModel>.from(songs);
    _currentIndex = startIndex.clamp(0, _queue.length - 1);
    await _playCurrentAtIndex();
  }

  void addToQueueNext(SongModel song) {
    if (_queue.isEmpty) {
      _queue = [song];
      return;
    }
    final insertAt = (_currentIndex + 1).clamp(0, _queue.length);
    _queue.insert(insertAt, song);
    notifyListeners();
  }

  void removeFromQueue(int index) {
    if (index < 0 || index >= _queue.length) return;
    if (index == _currentIndex) return;
    _queue.removeAt(index);
    if (index < _currentIndex) {
      _currentIndex--;
    }
    notifyListeners();
  }

  Future<void> _playCurrentAtIndex() async {
    if (_currentIndex < 0 || _currentIndex >= _queue.length) return;
    final song = _queue[_currentIndex];
    try {
      _currentSong = song;
      _position = Duration.zero;
      _duration = Duration(milliseconds: song.duration ?? 0);
      _recentIds.remove(song.id);
      _recentIds.insert(0, song.id);
      if (_recentIds.length > 30) {
        _recentIds.removeRange(30, _recentIds.length);
      }
      notifyListeners();
      unawaited(_savePersistedState());

      if (song.uri != null) {
        await _audioPlayer
            .setAudioSource(AudioSource.uri(Uri.parse(song.uri!)));
        await _audioPlayer.play();
      }
    } on Exception catch (e) {
      debugPrint('Error playing song: $e');
    }
  }

  Future<void> _handleTrackCompleted() async {
    if (_loopMode == LoopMode.one) {
      await _audioPlayer.seek(Duration.zero);
      await _audioPlayer.play();
      return;
    }
    if (_queue.isEmpty) return;
    if (_currentIndex + 1 < _queue.length) {
      await skipNext();
    } else if (_loopMode == LoopMode.all) {
      _currentIndex = 0;
      await _playCurrentAtIndex();
    }
  }

  Future<void> skipNext() async {
    if (_queue.isEmpty) return;
    if (_isShuffle && _queue.length > 1) {
      final candidates = List<int>.generate(_queue.length, (i) => i)
        ..remove(_currentIndex);
      candidates.shuffle();
      _currentIndex = candidates.first;
    } else {
      _currentIndex = (_currentIndex + 1) % _queue.length;
    }
    await _playCurrentAtIndex();
  }

  Future<void> skipPrevious() async {
    if (_queue.isEmpty) return;
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    _currentIndex = (_currentIndex - 1 + _queue.length) % _queue.length;
    await _playCurrentAtIndex();
  }

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  void toggleShuffle() {
    _isShuffle = !_isShuffle;
    notifyListeners();
  }

  void cycleLoopMode() {
    if (_loopMode == LoopMode.off) {
      _loopMode = LoopMode.all;
    } else if (_loopMode == LoopMode.all) {
      _loopMode = LoopMode.one;
    } else {
      _loopMode = LoopMode.off;
    }
    notifyListeners();
  }

  Future<void> toggleFavorite(int songId) async {
    if (_favoriteIds.contains(songId)) {
      _favoriteIds.remove(songId);
    } else {
      _favoriteIds.add(songId);
    }
    notifyListeners();
    await _savePersistedState();
  }

  Future<void> createPlaylist(String name, {SongModel? initialSong}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _customPlaylistMap.putIfAbsent(trimmed, () => []);
    if (initialSong != null &&
        !_customPlaylistMap[trimmed]!.contains(initialSong.id)) {
      _customPlaylistMap[trimmed]!.add(initialSong.id);
    }
    notifyListeners();
    await _savePersistedState();
  }

  Future<void> addSongToPlaylist(String playlistName, SongModel song) async {
    final ids = _customPlaylistMap.putIfAbsent(playlistName, () => []);
    if (!ids.contains(song.id)) {
      ids.add(song.id);
      notifyListeners();
      await _savePersistedState();
    }
  }

  Future<void> deletePlaylist(String playlistName) async {
    if (_customPlaylistMap.remove(playlistName) != null) {
      notifyListeners();
      await _savePersistedState();
    }
  }

  Future<void> togglePlayPause() async {
    if (_currentSong == null && _songs.isNotEmpty) {
      await playSong(_songs.first);
      return;
    }
    if (_audioPlayer.playing) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  @override
  void dispose() {
    _playingSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _playerStateSub?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}
