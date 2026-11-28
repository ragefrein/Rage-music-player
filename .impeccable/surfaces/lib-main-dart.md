---
version: 1
slug: "lib-main-dart"
primary_target: "lib/main.dart"
related_targets: ["lib/screens/home_screen.dart","lib/screens/audio_screen.dart","lib/screens/settings_screen.dart"]
---

# Surface Brief: Rage Music Android App Shell & Core Surfaces

- **Scope:** Full UI overhaul of all 5 primary tabs (`Home`, `Tracks`, `Discover`, `My Device`, `Profile`), docked `MiniPlayer`, `NowPlayingScreen`, `QueueSheet`, and `CollectionDetailScreen` (`Playlist` / `Album` detail).
- **Mode:** Operate (native Android / Flutter Material 3).
- **Pinned Reference:** User-uploaded editorial light music player screenshot (`media_1795864106633_61ba8267.jpg`) — crisp white ground, pure black ink, hairline dividers, razor-sharp signal-red `↗` section arrows, 2×2 playlist collage cards, square editorial album cards, top live playback status strip, docked minimalist mini-player, 5-tab monochrome bottom navigation, plus a first-class dark editorial mode toggle in Profile.

## Direction contract

- **THESIS:** An unembellished Swiss-editorial record-sleeve interface where pure white space, razor-thin hairlines, and a single Signal Red directional arrow (`↗`) let album artwork and playback state lead, refusing dark neon gradients, blurred glass cards, and noisy streaming-app banners.
- **OWN-WORLD:** Light default ground `#FFFFFF` with subtle `#F6F6F6` control surfaces, jet ink `#0A0A0A`, cool-neutral secondary `#737373`, hairline rules `#EAEAEA` (1px), and Signal Red `#E11D2E` reserved strictly for section action arrows (`↗`), active playback progress, and destructive/live accents. First-class Dark Editorial mode (`#0C0C0C` ground, `#161616` surface, `#F5F5F5` ink, `#262626` hairlines, `#FF3B4E` accent). Single crisp geometric grotesque hierarchy with tight display tracking (`-0.02em`), tabular numerals for track counts and durations, and consistent thin-stroke monochrome icons.
- **STORY:** Listeners immediately see what is playing, jump into curated 2×2 playlists or square albums with one tap, control audio from any tab via the docked mini-player, expand to full-screen Now Playing or Queue, browse/filter local tracks and device folders, discover & download songs, and tune EQ or theme in Profile.
- **FIRST VIEWPORT:** Edge-to-edge top bar with concentric vinyl-ring mark on left, centered 5-dot source indicator with core emblem, settings gear on right; active listening strip directly below (`28px` square artwork + active track title + live audio status & chevron `>`); bold `"Playlist"` section header paired with a Signal Red `↗` arrow above a horizontal carousel of `160×160` 2×2 collage cards with track counts; bold `"Albums"` section header paired with a Signal Red `↗` arrow above `164×164` square editorial album cards; anchored above a crisp hairline docked mini-player (top 2px red progress hairline, `44×44` square art, title/artist, output icon, solid play/pause) and 5-tab monochrome bottom navigation (`Home`, `Tracks`, `Discover`, `My Device`, `Profile`).
- **FORM:** User-pinned Swiss Editorial Record-Sleeve System (beats roll per brief-pinned rule; raised with Design Annual Plate Section's hairline discipline and untinted photography); `seed:8042818453877974`.
- **FINISH:** unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance.
