# Design System: Rage Music Player

<!-- impeccable:design-schema 1 -->

## Visual World

**Swiss-Editorial Record-Sleeve System** — a crisp, unembellished Android music interface modeled on gallery-grade print catalogues and physical vinyl sleeves. Pure white space, 1px hairline rules, untinted square album artwork, and a single Signal Red accent (`↗`) carry every screen.

## Color System (`RagePalette` in `lib/theme/rage_theme.dart`)

### Light Editorial (Default)
| Token | Hex | Role |
|---|---|---|
| `canvas` | `#FFFFFF` | Primary scaffold, top bar, bottom navigation, mini-player ground |
| `surface` | `#F6F6F6` | Inputs, spec strips, permission/profile cards |
| `surfaceElevated` | `#FAFAFA` | Subtle elevated containers |
| `ink` | `#0A0A0A` | Primary headings, active icons, solid primary buttons |
| `inkSecondary` | `#6B6B6B` | Artist subtitles, metadata, inactive captions |
| `inkTertiary` | `#9A9A9A` | Inactive nav icons, uppercase micro-labels |
| `hairline` | `#EAEAEA` | 1px structural dividers, artwork borders, sheet drag handles |
| `accent` | `#E11D2E` | Signal Red — section `↗` action arrows, active track highlight, playback progress hairline, favorite heart, EQ active bands |
| `accentSoft` | `#FDECEE` | Soft tint for lossless `FLAC`/`WAV` format tags |
| `chipBackground` | `#F2F2F2` | Inactive monochrome filter pills |
| `activePill` / `onActivePill` | `#0A0A0A` / `#FFFFFF` | Selected filter and preset pills |

### Dark Editorial (Toggleable in Profile)
| Token | Hex | Role |
|---|---|---|
| `canvas` | `#0C0C0C` | Matte charcoal primary ground |
| `surface` | `#161616` | Inputs, spec strips, cards |
| `surfaceElevated` | `#1E1E1E` | Elevated containers |
| `ink` | `#F5F5F5` | Primary ink & buttons |
| `inkSecondary` | `#A0A0A0` | Secondary metadata |
| `inkTertiary` | `#6E6E6E` | Muted icons & section labels |
| `hairline` | `#242424` | 1px dividers & borders |
| `accent` | `#FF3B4E` | Signal Red tuned for dark ground contrast |
| `accentSoft` | `#2B1316` | Dark lossless badge tint |

## Typography & Iconography

- **Typeface:** Bundled **Figtree** (`400`, `500`, `600`, `700`, `800` in `assets/fonts/`) — geometric neo-grotesk inspired by Spotify Mix/Circular, working 100% offline with crisp circular counters and tight display tracking.
- **Icon System:** **Phosphor Icons** (`phosphor_flutter`) across 100% of screens — `PhosphorIconsLight` / `PhosphorIconsRegular` for quiet chrome and inactive tabs, `PhosphorIconsFill` / `PhosphorIconsBold` for active states, primary transport, and Signal Red `↗` section arrows. Zero default Material `Icons.*`.
- **Scale:**
  - `headlineMedium`: `26sp`, `w800`, tracking `-0.8` (Screen & major section titles: `Playlist`, `Albums`, `Tracks`, `Discover`, `My Device`, `Profile`)
  - `headlineSmall`: `22sp`, `w800`, tracking `-0.6` (`Now Playing` title, detail headers, sheet titles)
  - `titleLarge`: `18sp`, `w700`, tracking `-0.4`
  - `titleMedium`: `15sp`, `w700`, tracking `-0.25` (Card titles, mini-player title)
  - `titleSmall`: `14sp`, `w600`, tracking `-0.15` (Track list titles, settings rows)
  - `bodySmall`: `12.5sp`, `w500` (Artists, track counts, durations)
  - `labelSmall`: `10.5sp`, `w600` (Bottom navigation labels, EQ dB/Hz labels)
- **Tabular Numerals:** `FontFeature.tabularFigures()` enforced on all track counts, timestamps, track indices, file sizes, and EQ values.

## Signature Components (`lib/widgets/`)

1. **`EditorialSectionHeader`**: Bold `headlineMedium` title paired with a `48×48dp` Signal Red north-east arrow (`Icons.north_east_rounded`).
2. **`PlaylistCollageArtwork`**: `158×158` crisp square (`10dp` radius) 2×2 artwork grid separated by subtle hairline cross-rules, falling back to deterministic geometric vinyl-groove swatches when tracks have no embedded cover art.
3. **`EditorialArtwork`**: Untinted square album/track sleeve with `0.75px` hairline frame and geometric sleeve fallback.
4. **`MiniPlayer`**: Docked above the 5-tab bar with a live `2px` Signal Red top progress hairline, `44×44` square artwork, title/artist, audio-output button, and solid play/pause button.
5. **5-Tab Monochrome Bottom Navigation**: `Home`, `Tracks`, `Discover`, `My Device`, `Profile` — filled ink active icon, muted thin outline inactive icon, `1px` top hairline, full safe-area bottom inset, and predictive Android Back return-to-Home behavior.

## Motion & Ergonomics

- **Authored Motion:** `NowPlayingScreen` artwork performs a single exponential ease-out scale shift (`0.94` paused ↔ `1.0` playing, `380ms`, `Curves.easeOutExpo`), paired with a smooth `300ms` slide-up route transition.
- **Touch Targets:** Minimum `48×48dp` on all header actions, arrow buttons, transport buttons, and track option triggers; edge-to-edge system bar insets honored via `SafeArea` and `AnnotatedRegion<SystemUiOverlayStyle>`.
