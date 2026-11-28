import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../theme/rage_theme.dart';

/// Deterministic editorial sleeve swatches for tracks lacking embedded artwork.
const _sleeveSwatches = <List<Color>>[
  [Color(0xFF171717), Color(0xFF323232)],
  [Color(0xFFBD232E), Color(0xFF7D121B)],
  [Color(0xFF213448), Color(0xFF111D29)],
  [Color(0xFF3E4E3C), Color(0xFF202A1E)],
  [Color(0xFF4A3B31), Color(0xFF261D17)],
  [Color(0xFF2C2A3B), Color(0xFF171622)],
  [Color(0xFFC94A1E), Color(0xFF7A280D)],
  [Color(0xFF244347), Color(0xFF112426)],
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
  return fmt == 'FLAC' || fmt == 'WAV' || fmt == 'ALAC' || fmt == 'AIF' || fmt == 'AIFF';
}

/// Editorial section header featuring bold grotesque display title
/// and the signature Signal Red north-east action arrow (`↗`).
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
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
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
                  child: Icon(
                    Icons.north_east_rounded,
                    color: p.accent,
                    size: 22,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Crisp square album/track artwork with editorial sleeve fallback.
class EditorialArtwork extends StatelessWidget {
  const EditorialArtwork({
    super.key,
    required this.songId,
    this.title = '',
    this.size = 56,
    this.radius = 8,
    this.showBorder = true,
  });

  final int songId;
  final String title;
  final double size;
  final double radius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final swatch = _sleeveSwatches[songId.abs() % _sleeveSwatches.length];
    final initial = title.trim().isNotEmpty
        ? title.trim().substring(0, 1).toUpperCase()
        : 'R';

    return Container(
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
              // Subtle concentric groove geometry
              Positioned(
                right: -size * 0.18,
                bottom: -size * 0.18,
                child: Container(
                  width: size * 0.72,
                  height: size * 0.72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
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
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: size * 0.3,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 18,
                            height: 2,
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ],
                      )
                    : Icon(
                        Icons.music_note_rounded,
                        color: Colors.white.withValues(alpha: 0.88),
                        size: size * 0.44,
                      ),
              ),
            ],
          ),
        ),
      ),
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
  });

  final List<SongModel> songs;
  final int seed;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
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
            width: half * 0.34,
            height: half * 0.34,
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

    return Container(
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
          // Razor-thin hairline cross inside the 2x2 collage
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _CollageGridPainter(
                  color: p.canvas.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
        ],
      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: highlighted ? p.accentSoft : p.chipBackground,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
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
