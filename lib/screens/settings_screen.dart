import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import '../services/audio_provider.dart';
import '../theme/rage_theme.dart';
import '../widgets/editorial_components.dart';
import '../widgets/track_options_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    this.onOpenOutput,
  });

  final VoidCallback? onOpenOutput;

  void _openEqualizerSheet(BuildContext context) {
    final p = context.palette;
    const bandLabels = ['60Hz', '230Hz', '910Hz', '3.6k', '14k'];
    const presets = <String, List<double>>{
      'Flat': [0, 0, 0, 0, 0],
      'Bass Boost': [6, 4, 0, 1, 2],
      'Vocal': [-2, 1, 5, 4, 1],
      'Hi-Res': [3, 1, 0, 3, 5],
      'Late Night': [2, 3, 1, -2, -3],
    };

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Consumer<AudioProvider>(
          builder: (ctx, audio, _) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Equalizer',
                              style: Theme.of(ctx).textTheme.headlineSmall,
                            ),
                            Text(
                              'Preset: ${audio.eqPreset}',
                              style: Theme.of(ctx).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        Switch(
                          value: audio.eqEnabled,
                          activeTrackColor: p.accent,
                          onChanged: audio.setEqEnabled,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 34,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: presets.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (ctx, i) {
                          final key = presets.keys.elementAt(i);
                          final selected = audio.eqPreset == key;
                          return GestureDetector(
                            onTap: () => audio.setEqPreset(key, presets[key]!),
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color:
                                    selected ? p.activePill : p.chipBackground,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                key,
                                style: TextStyle(
                                  fontFamily: RageTheme.fontFamily,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: selected ? p.onActivePill : p.ink,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 190,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(5, (i) {
                          final val = audio.eqBands[i];
                          return Column(
                            children: [
                              Text(
                                '${val >= 0 ? '+' : ''}${val.round()}dB',
                                style: Theme.of(ctx)
                                    .textTheme
                                    .labelSmall
                                    ?.merge(RageTheme.tabularStyle),
                              ),
                              Expanded(
                                child: RotatedBox(
                                  quarterTurns: 3,
                                  child: SliderTheme(
                                    data: SliderTheme.of(ctx).copyWith(
                                      trackHeight: 2.5,
                                      activeTrackColor: audio.eqEnabled
                                          ? p.accent
                                          : p.inkTertiary,
                                      inactiveTrackColor: p.hairline,
                                      thumbColor: p.ink,
                                      thumbShape: const RoundSliderThumbShape(
                                        enabledThumbRadius: 6,
                                      ),
                                    ),
                                    child: Slider(
                                      value: val,
                                      min: -12,
                                      max: 12,
                                      onChanged: (v) => audio.setEqBand(i, v),
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                bandLabels[i],
                                style: Theme.of(ctx)
                                    .textTheme
                                    .labelSmall
                                    ?.merge(RageTheme.tabularStyle),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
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

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Text(
            'Profile',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.hairline),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: p.ink,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: ConcentricRingIcon(
                      color: p.canvas,
                      size: 26,
                      accentDot: p.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rage Music',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${audio.songs.length} tracks · ${audio.albums.length} albums · ${audio.favoriteSongs.length} favorites',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.merge(RageTheme.tabularStyle),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const _SectionLabel('APPEARANCE'),
          const SizedBox(height: 6),
          _SettingsRow(
            icon: audio.isDarkMode
                ? PhosphorIconsRegular.moon
                : PhosphorIconsRegular.sun,
            title: 'Dark Editorial Mode',
            subtitle: audio.isDarkMode
                ? 'Matte charcoal dark theme active'
                : 'Crisp white light theme (default)',
            trailing: Switch(
              value: audio.isDarkMode,
              activeTrackColor: p.accent,
              onChanged: audio.setDarkMode,
            ),
            onTap: () => audio.setDarkMode(!audio.isDarkMode),
          ),
          Divider(color: p.hairline, height: 1),

          const SizedBox(height: 22),
          const _SectionLabel('AUDIO & PLAYBACK'),
          const SizedBox(height: 6),
          _SettingsRow(
            icon: PhosphorIconsRegular.faders,
            title: 'Equalizer (EQ)',
            subtitle: audio.eqEnabled
                ? 'Active · ${audio.eqPreset} preset'
                : 'Off · Tap to tune 5-band frequency',
            trailing: PhosphorIcon(
              PhosphorIconsRegular.caretRight,
              color: p.inkSecondary,
              size: 16,
            ),
            onTap: () => _openEqualizerSheet(context),
          ),
          Divider(color: p.hairline, height: 1),
          _SettingsRow(
            icon: PhosphorIconsRegular.broadcast,
            title: 'Audio Output',
            subtitle: audio.outputDevice,
            trailing: PhosphorIcon(
              PhosphorIconsRegular.caretRight,
              color: p.inkSecondary,
              size: 16,
            ),
            onTap: onOpenOutput,
          ),
          Divider(color: p.hairline, height: 1),
          _SettingsRow(
            icon: PhosphorIconsRegular.folderSimple,
            title: 'Download Folder',
            subtitle: '/storage/emulated/0/Music/RageMusic',
            trailing: PhosphorIcon(
              PhosphorIconsRegular.caretRight,
              color: p.inkSecondary,
              size: 16,
            ),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Downloads save to /storage/emulated/0/Music/RageMusic',
                  ),
                ),
              );
            },
          ),
          Divider(color: p.hairline, height: 1),

          const SizedBox(height: 22),
          const _SectionLabel('LIBRARY'),
          const SizedBox(height: 6),
          _SettingsRow(
            icon: PhosphorIconsRegular.listPlus,
            title: 'Create New Playlist',
            subtitle: '${audio.playlists.length} playlists available',
            trailing: PhosphorIcon(
              PhosphorIconsBold.arrowUpRight,
              color: p.accent,
              size: 18,
            ),
            onTap: () => showCreatePlaylistDialog(context),
          ),
          Divider(color: p.hairline, height: 1),
          _SettingsRow(
            icon: PhosphorIconsRegular.arrowsClockwise,
            title: 'Rescan Local Storage',
            subtitle: 'Refresh FLAC, MP3, and M4A tracks on device',
            trailing: PhosphorIcon(
              PhosphorIconsRegular.caretRight,
              color: p.inkSecondary,
              size: 16,
            ),
            onTap: () async {
              await audio.fetchSongs();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Library updated (${audio.songs.length} tracks)',
                    ),
                  ),
                );
              }
            },
          ),
          Divider(color: p.hairline, height: 1),

          const SizedBox(height: 22),
          const _SectionLabel('ABOUT'),
          const SizedBox(height: 6),
          _SettingsRow(
            icon: PhosphorIconsRegular.info,
            title: 'Rage Music Player',
            subtitle: 'Version 1.0.0 · Lossless FLAC & Local Audio',
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Text(
      text,
      style: TextStyle(
        fontFamily: RageTheme.fontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        color: p.inkTertiary,
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final PhosphorIconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            PhosphorIcon(icon, color: p.ink, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
