import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../theme/rage_theme.dart';

/// High-craft editorial record-sleeve swatches for tracks lacking embedded cover art.
const _sleeveSwatches = <List<Color>>[
  [Color(0xFF18181B), Color(0xFF2E2E34)],
  [Color(0xFFD62839), Color(0xFF8C1420)],
  [Color(0xFF1D3557), Color(0xFF0E1D33)],
  [Color(0xFF2E4A3E), Color(0xFF182921)],
  [Color(0xFFDC5B21), Color(0xFF8E300B)],
  [Color(0xFF3A2D4C), Color(0xFF1E1729)],
  [Color(0xFF1E555C), Color(0xFF0E2C30)],
  [Color(0xFF5A3E36), Color(0xFF2C1E1A)],
];

String formatDuration(Duration? duration) {
  if (duration == null || duration.inMilliseconds <= 0) return '0:00';
  final totalSeconds = duration.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

String audioFormatLabel(SongModel song) {
  final ext = song.fileExtension.trim().toUpperCase();
  if (ext.isNotEmpty) return ext;
  final data = song.data.toLowerCase();
  if (data.endsWith('.flac')) return 'FLAC';
  if (data.endsWith('.wav')) return 'WAV';
  if (data.endsWith('.alac')) return 'ALAC';
  if (data.endsWith('.m4a')) return 'M4A';
  if (data.endsWith('.ogg')) return 'OGG';
  if (data.endsWith('.opus')) return 'OPUS';
  if (data.endsWith('.webm')) return 'WEBM';
  return 'MP3';
}

bool isLosslessSong(SongModel song) {
  final fmt = audioFormatLabel(song);
  return fmt == 'FLAC' ||
      fmt == 'WAV' ||
      fmt == 'ALAC' ||
      fmt == 'AIF' ||
      fmt == 'AIFF';
}

/// Editorial section header with punchy Figtree ExtraBold heading
/// and the signature Signal Red Phosphor north-east arrow (`↗`).
class EditorialSectionHeader extends StatelessWidget {
  const EditorialSectionHeader({
    super.key,
    required this.title,
    this.onAction,
    this.actionTooltip,
    this.trailingText,
  });

  final String title;
  final VoidCallback? onAction;
  final String? actionTooltip;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailingText != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(
                trailingText!,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.merge(RageTheme.tabularStyle),
              ),
            ),
          if (onAction != null)
            Semantics(
              button: true,
              label: actionTooltip ?? 'Open $title',
              child: InkWell(
                onTap: onAction,
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: PhosphorIcon(
                      PhosphorIconsBold.arrowUpRight,
                      color: p.accent,
                      size: 21,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Crisp square album/track artwork with optional editorial elevation & geometric sleeve fallback.
class EditorialArtwork extends StatelessWidget {
  const EditorialArtwork({
    super.key,
    required this.songId,
    this.title = '',
    this.size = 56,
    this.radius = 8,
    this.showBorder = true,
    this.elevated = false,
  });

  final int songId;
  final String title;
  final double size;
  final double radius;
  final bool showBorder;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final brightness = Theme.of(context).brightness;
    final swatch = _sleeveSwatches[songId.abs() % _sleeveSwatches.length];
    final initial = title.trim().isNotEmpty
        ? title.trim().substring(0, 1).toUpperCase()
        : 'R';

    final box = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: showBorder ? Border.all(color: p.hairline, width: 0.75) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: QueryArtworkWidget(
        id: songId,
        type: ArtworkType.AUDIO,
        artworkWidth: size,
        artworkHeight: size,
        artworkFit: BoxFit.cover,
        artworkBorder: BorderRadius.zero,
        keepOldArtwork: true,
        nullArtworkWidget: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: swatch,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -size * 0.2,
                bottom: -size * 0.2,
                child: Container(
                  width: size * 0.76,
                  height: size * 0.76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                      width: 1.1,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -size * 0.04,
                bottom: -size * 0.04,
                child: Container(
                  width: size * 0.44,
                  height: size * 0.44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                      width: 1,
                    ),
                  ),
                ),
              ),
              Center(
                child: size >= 90
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            initial,
                            style: TextStyle(
                              fontFamily: RageTheme.fontFamily,
                              color: Colors.white.withValues(alpha: 0.94),
                              fontSize: size * 0.34,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.5,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 20,
                            height: 2.5,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      )
                    : PhosphorIcon(
                        PhosphorIconsFill.musicNotesSimple,
                        color: Colors.white.withValues(alpha: 0.9),
                        size: size * 0.42,
                      ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!elevated) return box;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: RageTheme.artworkShadow(brightness),
      ),
      child: box,
    );
  }
}

/// 2×2 editorial collage card matching the Playlist carousel in the reference UI.
class PlaylistCollageArtwork extends StatelessWidget {
  const PlaylistCollageArtwork({
    super.key,
    required this.songs,
    required this.seed,
    this.size = 158,
    this.radius = 10,
    this.elevated = true,
  });

  final List<SongModel> songs;
  final int seed;
  final double size;
  final double radius;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final brightness = Theme.of(context).brightness;
    final half = (size - 1.5) / 2;

    Widget buildTile(int slot) {
      if (slot < songs.length) {
        final s = songs[slot];
        return EditorialArtwork(
          songId: s.id,
          title: s.title,
          size: half,
          radius: 0,
          showBorder: false,
        );
      }
      final swatch =
          _sleeveSwatches[(seed + slot * 3).abs() % _sleeveSwatches.length];
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: swatch,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Container(
            width: half * 0.36,
            height: half * 0.36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.28),
                width: 1.2,
              ),
            ),
          ),
        ),
      );
    }

    final collage = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.hairline, width: 0.75),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: buildTile(0)),
                    Expanded(child: buildTile(1)),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: buildTile(2)),
                    Expanded(child: buildTile(3)),
                  ],
                ),
              ),
            ],
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _CollageGridPainter(
                  color: p.canvas.withValues(alpha: 0.38),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (!elevated) return collage;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: RageTheme.artworkShadow(brightness),
      ),
      child: collage,
    );
  }
}

class _CollageGridPainter extends CustomPainter {
  const _CollageGridPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CollageGridPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Minimalist concentric ring app emblem matching the top-left icon in the reference.
class ConcentricRingIcon extends StatelessWidget {
  const ConcentricRingIcon({
    super.key,
    required this.color,
    this.size = 22,
    this.accentDot,
  });

  final Color color;
  final double size;
  final Color? accentDot;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ConcentricPainter(color: color, accentDot: accentDot),
      ),
    );
  }
}

class _ConcentricPainter extends CustomPainter {
  const _ConcentricPainter({required this.color, this.accentDot});
  final Color color;
  final Color? accentDot;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawCircle(center, size.width * 0.45, outer);
    canvas.drawCircle(center, size.width * 0.25, outer);
    if (accentDot != null) {
      canvas.drawCircle(
        center,
        size.width * 0.1,
        Paint()..color = accentDot!,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ConcentricPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.accentDot != accentDot;
}

/// Compact lossless / format pill badge.
class FormatTag extends StatelessWidget {
  const FormatTag({
    super.key,
    required this.label,
    this.highlighted = false,
  });

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: highlighted ? p.accentSoft : p.chipBackground,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: RageTheme.fontFamily,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: highlighted ? p.accent : p.inkSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
