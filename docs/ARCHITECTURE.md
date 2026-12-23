# SoftPlayer architecture

This document explains how SoftPlayer's Flutter app is put together, so you can
find your way around the code before making a change. For setup instructions,
see [CONTRIBUTING.md](../CONTRIBUTING.md).

## Big picture

SoftPlayer is a single Flutter app that uses **Provider** for state,
**media_kit** for playback, **audio_service** for background audio, and
**Hive** for local storage. Everything runs on the device; there is no backend.

```mermaid
flowchart TD
    subgraph UI["UI layer (lib/screens, lib/widgets)"]
        Screens["Screens<br/>home, now playing, video player,<br/>libraries, settings"]
        Widgets["Widgets<br/>mini players, tiles, EQ sheet,<br/>sleep timer, drawer"]
    end

    subgraph State["State (lib/providers)"]
        Player["PlayerProvider"]
        Video["VideoPlayerProvider"]
        Playlist["PlaylistProvider"]
        Theme["ThemeProvider"]
        Selection["SelectionProvider"]
    end

    subgraph Services["Services (lib/services)"]
        Handler["SoftAudioHandler<br/>(audio_service + media_kit)"]
        Storage["StorageService<br/>(Hive boxes)"]
        Lyrics["LyricsService<br/>(.lrc / .txt sidecars)"]
        OpenWith["OpenMediaService<br/>(Open with / shared files)"]
        HomeWidget["MediaWidgetService<br/>(Android home widget)"]
    end

    subgraph Platform["Device"]
        Files["Local audio & video files"]
        OS["Notification, lock screen,<br/>PiP, home screen widget"]
    end

    Screens --> State
    Widgets --> State
    Player --> Handler
    Player --> Storage
    Video --> Storage
    Playlist --> Storage
    Theme --> Storage
    Screens --> Lyrics
    Handler --> OS
    HomeWidget --> OS
    OpenWith --> Screens
    Playlist --> Files
    Handler --> Files
```

## Start-up sequence (`lib/main.dart`)

1. `MediaKit.ensureInitialized()` prepares the native playback engine.
2. `StorageService.init()` opens the Hive boxes (settings, media library,
   recently played, playlists and playlist metadata).
3. `OpenMediaService` starts listening for files opened with SoftPlayer from
   other apps, and `MediaWidgetService` prepares the Android home screen widget.
4. `AudioService.init()` creates `SoftAudioHandler`, which runs playback as a
   foreground service with a media notification and lock-screen controls.
5. The providers are created and wired together:
   - when the current track's artwork changes, `ThemeProvider` re-derives the
     app colors from it;
   - when audio or video playback changes, the home screen widget is updated.
6. `runApp` mounts `SoftPlayerApp` inside a `MultiProvider`, starting at the
   splash screen. Media opened from outside the app is routed to the right
   player once the UI is ready.

## Layers

### `lib/core/`

Shared building blocks that are not tied to one screen:

- `theme/app_theme.dart`: light and dark themes and design tokens.
- `layout/library_layout.dart`: layout helpers shared by the library screens.
- `ui/app_scroll_behavior.dart`: app-wide scroll behaviour.

### `lib/models/`

- `media_model.dart`: `MediaModel`, the Hive-backed record for one audio or video
  item (path, title, artist, album, artwork, duration, play statistics, and so on).
- `media_model.g.dart`: the generated Hive adapter. Regenerate it with
  `dart run build_runner build --delete-conflicting-outputs` after changing the model.

### `lib/providers/`

`ChangeNotifier` classes that hold app state and expose it to the UI:

| Provider | Responsibility |
| --- | --- |
| `PlayerProvider` | Audio queue, playback state, shuffle/repeat, speed, sleep timer, equalizer, crossfade and gapless settings. Talks to `SoftAudioHandler`. |
| `VideoPlayerProvider` | Video playback, aspect ratio, subtitles, gestures and Picture-in-Picture state. |
| `PlaylistProvider` | Library scanning and indexing, playlists, favorites, folders, recent items and search. |
| `ThemeProvider` | Light/dark mode, accent color, and artwork-driven dynamic colors. |
| `SelectionProvider` | Multi-select state for batch actions in the libraries. |

### `lib/services/`

Integration code with no UI:

| Service | Responsibility |
| --- | --- |
| `audio_handler.dart` | `SoftAudioHandler`, a `BaseAudioHandler` wrapping media_kit for background playback. |
| `storage_service.dart` | Opens and reads/writes the Hive boxes. |
| `video_service.dart` | Creates and manages individual video players. |
| `lyrics_service.dart` | Loads synced `.lrc` or plain `.txt` lyrics stored next to a media file. |
| `open_media_service.dart` | Receives files opened or shared from other apps. |
| `media_widget_service.dart` | Pushes "Now Playing" info to the Android home screen widget. |

### `lib/screens/` and `lib/widgets/`

Screens are full pages (home, audio/video/playlist/favorite/recent libraries,
album, artist and folder details, now playing, video player, search, settings,
about, privacy policy, terms). Widgets are the reusable pieces they are built
from, such as the mini players, media tiles and grid tiles, the equalizer and
sleep-timer sheets, and the glass container used across the design.

## Media indexing

- **Audio** is discovered with [`on_audio_query`](https://pub.dev/packages/on_audio_query),
  which reads the platform media store and embedded tags.
- **Video** is discovered with [`photo_manager`](https://pub.dev/packages/photo_manager),
  with thumbnails generated lazily by [`get_thumbnail_video`](https://pub.dev/packages/get_thumbnail_video).
- Results are stored as `MediaModel` records in Hive so the library opens
  quickly and keeps favorites, playlists and play statistics between launches.

## Data and privacy

All state lives in Hive boxes inside the app's private storage. SoftPlayer has
no analytics, ads or accounts. The `INTERNET` permission exists only so that
media from a URL can be played; nothing is uploaded.

## Other parts of the repository

| Path | What it is |
| --- | --- |
| `landing_page/` | React + Vite marketing site ([README](../landing_page/README.md)). |
| `web/privacy.html` | Hosted privacy policy page. |
| `docs/store-listing/` | Google Play listing copy. |
| `docs/assets/` | Images used by the docs and the store listing. |
| `tool/probes/` | Manual, device-only scripts used during development. |
| `test/` | Automated tests run in CI. |
