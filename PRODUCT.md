# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

Music listeners on Android who want a fast, clean, distraction-free personal music player to organize and play local offline audio libraries (including FLAC, MP3, and M4A files), manage playlists and albums, and search/download tracks on mobile hardware.

## Product Purpose

Rage Music Player provides an editorial, ultra-clean Android audio playback and library management experience across five primary workflows: Home curation (Playlists and Albums), full Tracks & Queue browsing, Discover search & download, My Device local file/folder management, and Profile/Settings (Equalizer, theme switching, and storage preferences).

## Positioning

Combines Swiss-minimalist visual precision and instant local library access in a compact Android player that treats album artwork and playback clarity as the focal point, without visual clutter.

## Operating Context

Used primarily one-handed on Android smartphones (verified on Android 13 / API 33 hardware, 1080×2400 class displays) in both daylight and low-light environments, transitioning frequently between browsing collections, controlling playback via a persistent mini-player, and opening full-screen Now Playing controls.

## Capabilities and Constraints

- Flutter + Material 3 Android application using `just_audio`, `on_audio_query`, `permission_handler`, `provider`, `youtube_explode_dart`, `dio`, and `path_provider`.
- Must support Android 13+ (`READ_MEDIA_AUDIO`) and legacy (`READ_EXTERNAL_STORAGE`) storage permissions cleanly with clear recovery states when denied.
- 5-tab bottom navigation structure: Home, Tracks, Discover, My Device, Profile.
- Default Light Mode matching the user-provided minimalist white/black/signal-red editorial reference, plus a first-class Dark Mode toggle in Profile/Settings.
- GitHub repository (`origin/main`) must receive commits and pushes after every 2 new features or UI overhaul milestones.

## Brand Commitments

- Product name: **Rage Music** (`Rage Music Player`).
- Pinned visual reference provided by the user: crisp white editorial light theme, pure black primary ink, hairline dividers, sharp signal-red north-east arrows (`↗`) on section headers, 2×2 collage playlist cards, square editorial album cards, top live/active playback strip, docked hairline mini-player with audio output & play/pause icons, and 5-tab monochrome bottom navigation.

## Evidence on Hand

- Existing Flutter codebase in `lib/` (`AudioProvider`, `YoutubeService`, `HomeScreen`, `AudioScreen`, `SettingsScreen`).
- Connected Android 13 test hardware (`2201117PG` via wireless ADB).
- User-uploaded reference UI image (`media_1795864106633_61ba8267.jpg`).

## Product Principles

- **Artwork and typography lead:** Keep surfaces clean and neutral so album covers and clear hierarchy carry the screen.
- **Zero-friction playback control:** Active playback status and play/pause controls stay one tap away on every tab via the docked mini-player and top status strip.
- **Real local data, honest states:** Group real device songs into playlists, albums, and format/folder views, and show crisp empty/permission recovery states rather than dead placeholders.
- **Native Android ergonomics:** 48dp touch targets, edge-to-edge system insets, working system Back navigation, and crisp Material 3 tactile feedback.
