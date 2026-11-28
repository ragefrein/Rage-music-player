import 'package:flutter/foundation.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'dart:io';

class YoutubeService {
  final YoutubeExplode _yt = YoutubeExplode();
  late final Dio _dio;

  YoutubeService() {
    _dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 10),
    ));
    // Abaikan error sertifikat SSL untuk mengatasi CERTIFICATE_VERIFY_FAILED pada server proxy (Android lama)
    (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
      return client;
    };
  }

  Future<List<Video>> searchSongs(String query) async {
    try {
      final searchList = await _yt.search.search(query);
      return searchList.take(15).toList();
    } catch (e) {
      debugPrint('Error searching songs: $e');
      return [];
    }
  }

  Future<String> downloadAudio(Video video, Function(double) onProgress) async {
    if (Platform.isAndroid) {
      await Permission.audio.request();
      await Permission.storage.request();
    }

    Directory? dir;
    if (Platform.isAndroid) {
      dir = Directory('/storage/emulated/0/Music/RageMusic');
      try {
        if (!await dir.exists()) await dir.create(recursive: true);
      } catch (e) {
        dir = await getExternalStorageDirectory(); 
      }
    } else {
      dir = await getApplicationDocumentsDirectory();
    }

    String safeTitle = video.title.replaceAll(RegExp(r'[^\w\s]+'), '').trim();

    // STRATEGI 1: LOKAL (Youtube Explode) — Download langsung pakai stream client, bukan URL
    // Ini menghindari error 403 karena YoutubeExplode menangani auth headers sendiri
    try {
      final manifest = await _yt.videos.streamsClient.getManifest(video.id);
      
      // Pilih stream MP4/M4A dulu (paling kompatibel dengan ExoPlayer/just_audio),
      // fallback ke format apapun dengan bitrate tertinggi
      final audioStreams = manifest.audioOnly.toList();
      audioStreams.sort((a, b) => b.bitrate.compareTo(a.bitrate));
      
      // Cari stream MP4 (codec AAC) dulu
      final mp4Streams = audioStreams.where(
        (s) => s.container.name.toLowerCase() == 'mp4' || 
               s.container.name.toLowerCase() == 'm4a'
      ).toList();
      
      final streamInfo = mp4Streams.isNotEmpty ? mp4Streams.first : audioStreams.first;
      
      // Tentukan ekstensi file yang benar berdasarkan container sebenarnya
      final container = streamInfo.container.name.toLowerCase();
      String ext;
      if (container == 'mp4' || container == 'm4a') {
        ext = 'm4a';
      } else if (container == 'webm') {
        ext = 'webm';
      } else {
        ext = container; // fallback
      }
      
      final safePath = '${dir?.path ?? ""}/$safeTitle.$ext';
      debugPrint('Audio container: $container, codec: ${streamInfo.codec}, bitrate: ${streamInfo.bitrate}');
      
      final stream = _yt.videos.streamsClient.get(streamInfo);
      
      final file = File(safePath);
      final fileStream = file.openWrite();
      final totalBytes = streamInfo.size.totalBytes;
      var receivedBytes = 0;
      int lastUpdate = DateTime.now().millisecondsSinceEpoch;

      await for (final chunk in stream) {
        fileStream.add(chunk);
        receivedBytes += chunk.length;
        if (totalBytes > 0) {
          final now = DateTime.now().millisecondsSinceEpoch;
          if (now - lastUpdate > 150 || receivedBytes == totalBytes) {
            onProgress(receivedBytes / totalBytes);
            lastUpdate = now;
          }
        }
      }

      await fileStream.flush();
      await fileStream.close();
      debugPrint('YoutubeExplode Lokal Berhasil -> $safePath');
      return safePath;
    } catch (e) {
      debugPrint('Lokal YoutubeExplode gagal: $e');
      // Hapus file yang gagal kalau ada
      try {
        final possibleExts = ['m4a', 'webm', 'mp4'];
        for (var ext in possibleExts) {
          try { await File('${dir?.path ?? ""}/$safeTitle.$ext').delete(); } catch (_) {}
        }
      } catch (_) {}
    }

    // STRATEGI 2: INVIDIOUS API (Fallback jika YoutubeExplode gagal)
    String? finalStreamUrl;
    String fallbackExt = 'm4a'; // Default extension untuk fallback
    final invidiousInstances = [
      'https://inv.nadeko.net',
      'https://invidious.nerdvpn.de',
      'https://invidious.privacyredirect.com',
      'https://inv.tux.pizza',
    ];
    for (var instance in invidiousInstances) {
      try {
        final res = await _dio.get(
          '$instance/api/v1/videos/${video.id.value}',
          options: Options(
            receiveTimeout: const Duration(seconds: 8),
          ),
        );
        if (res.statusCode == 200) {
          final formats = res.data['adaptiveFormats'] as List;
          final audioFormats = formats.where((f) => f['type'].toString().contains('audio')).toList();
          if (audioFormats.isNotEmpty) {
            // Pilih format MP4/M4A dulu, lalu sort bitrate
            final mp4Audio = audioFormats.where((f) => 
              f['container'] == 'mp4' || f['container'] == 'm4a' ||
              f['type'].toString().contains('mp4') || f['type'].toString().contains('aac')
            ).toList();
            final chosen = mp4Audio.isNotEmpty ? mp4Audio : audioFormats;
            chosen.sort((a, b) => (b['bitrate'] as int? ?? 0).compareTo(a['bitrate'] as int? ?? 0));
            finalStreamUrl = chosen.first['url'];
            // Tentukan ekstensi dari tipe
            final mimeType = (chosen.first['type'] ?? '').toString();
            if (mimeType.contains('webm')) {
              fallbackExt = 'webm';
            } else {
              fallbackExt = 'm4a';
            }
            debugPrint('Invidious API Berhasil ($instance)');
            break;
          }
        }
      } catch (e) {
        debugPrint('Invidious $instance gagal: $e');
      }
    }

    // STRATEGI 3: PIPED API (Fallback kedua)
    if (finalStreamUrl == null) {
      final instances = [
        'https://pipedapi.kavin.rocks',
        'https://pipedapi.r4fo.com',
        'https://api.piped.yt',
      ];
      for (var instance in instances) {
        try {
          final response = await _dio.get(
            '$instance/streams/${video.id.value}',
            options: Options(
              receiveTimeout: const Duration(seconds: 8),
            ),
          );
          if (response.statusCode == 200) {
            final audioStreams = response.data['audioStreams'] as List;
            if (audioStreams.isNotEmpty) {
              // Pilih format M4A/MP4 dulu
              final mp4Streams = audioStreams.where((s) =>
                (s['mimeType'] ?? '').toString().contains('mp4') ||
                (s['mimeType'] ?? '').toString().contains('aac')
              ).toList();
              final chosen = mp4Streams.isNotEmpty ? mp4Streams : audioStreams;
              chosen.sort((a, b) => (b['bitrate'] as int).compareTo(a['bitrate'] as int));
              finalStreamUrl = chosen.first['url'];
              final mimeType = (chosen.first['mimeType'] ?? '').toString();
              if (mimeType.contains('webm')) {
                fallbackExt = 'webm';
              } else {
                fallbackExt = 'm4a';
              }
              debugPrint('Piped API Berhasil ($instance)');
              break;
            }
          }
        } catch (e) {
          debugPrint('Piped $instance gagal: $e');
        }
      }
    }

    // Jika semua API fallback juga gagal
    if (finalStreamUrl == null) {
      throw Exception("Semua server gagal. Coba lagi nanti atau periksa koneksi internet.");
    }

    // Download dari URL API fallback (Invidious/Piped)
    final fallbackPath = '${dir?.path ?? ""}/$safeTitle.$fallbackExt';
    int lastUpdate = DateTime.now().millisecondsSinceEpoch;
    
    await _dio.download(
      finalStreamUrl,
      fallbackPath,
      options: Options(
        headers: {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Safari/537.36'},
        receiveTimeout: const Duration(minutes: 5),
      ),
      onReceiveProgress: (count, total) {
        if (total != -1) {
          final now = DateTime.now().millisecondsSinceEpoch;
          if (now - lastUpdate > 150 || count == total) {
            onProgress(count / total);
            lastUpdate = now;
          }
        }
      },
    );

    return fallbackPath;
  }

  void dispose() {
    _yt.close();
  }
}
