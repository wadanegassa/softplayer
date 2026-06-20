# SoftPlayer

**SoftPlayer** is an aesthetics-first, high-fidelity local media player for Android and iOS devices. Built using Flutter and React, it is designed from the ground up to deliver a premium, fluid, and completely offline-first listening and viewing experience.

---

## 🛠 Technology Stack

### Mobile App (Flutter)
- **Framework**: [Flutter](https://flutter.dev/) (SDK `>=3.9.0 <4.0.0`)
- **Language**: [Dart](https://dart.dev/)
- **Core Playback Engine**: [media_kit](https://pub.dev/packages/media_kit) & [media_kit_video](https://pub.dev/packages/media_kit_video) (unified player engine for both audio and video playback, featuring hardware acceleration and platform-native decoders)
- **Background Playback Integration**: [audio_service](https://pub.dev/packages/audio_service) (system media controls, status notifications, and lock-screen integration)
- **State Management**: [provider](https://pub.dev/packages/provider) (modular ChangeNotifiers)
- **Local Storage / DB**: [hive](https://pub.dev/packages/hive) & [hive_flutter](https://pub.dev/packages/hive_flutter) (high-performance, key-value storage engine)
- **UI & Animations**: [flutter_animate](https://pub.dev/packages/flutter_animate) (micro-animations, shimmers, and smooth transitions) & [palette_generator](https://pub.dev/packages/palette_generator) (artwork-driven ambient background color derivation)
- **System Handlers**: [permission_handler](https://pub.dev/packages/permission_handler), [screen_brightness](https://pub.dev/packages/screen_brightness), [share_plus](https://pub.dev/packages/share_plus), [simple_pip_mode](https://pub.dev/packages/simple_pip_mode)

### Web Landing Page (React)
- **Build Tool**: [Vite](https://vite.dev/)
- **Framework**: [React](https://react.dev/)
- **Styling**: Vanilla CSS (highly-optimized layout styling and responsiveness)
- **Interactive Simulator**: Features a mock device simulator that previews the Now Playing screen (with dynamic album-art theme extraction), equalizer adjustments, and gestures.

---

## 📐 Project Architecture & Codebase Map

The project separates concerns cleanly across logic, state, services, and high-fidelity layouts:

```
softplayer/
├── android/                   # Native Android configuration
├── ios/                       # Native iOS configuration
├── assets/                    # Graphic elements and app logo
├── landing_page/              # React + Vite web source and build configs
│   ├── src/
│   │   ├── components/        # React interface components
│   │   │   ├── AppShowcase.jsx # Interactive mobile player simulator
│   │   │   ├── Features.jsx    # Core value proposition list
│   │   │   ├── Hero.jsx        # Call to action and branding
│   │   │   └── Screenshots.jsx # Mock layout preview carousel
│   │   └── index.css          # Core CSS styling rules
│   └── package.json
├── lib/                       # Flutter Mobile source code
│   ├── core/                  # Shared style tokens, utilities, and helper models
│   ├── models/                # Database/Hive serialization structures
│   │   └── media_model.dart   # Main MediaModel class
│   ├── providers/             # UI State management files
│   │   ├── player_provider.dart    # Manages audio player events, timers, & settings
│   │   ├── playlist_provider.dart  # Handles library scanning, indexing, & favorites
│   │   ├── theme_provider.dart     # Dynamic theme colors generation
│   │   └── video_player_provider.dart # Manages video media controller and aspect-ratio state
│   ├── screens/               # High-fidelity screens and modal sheets
│   │   ├── home_screen.dart        # Main hub (tabs for Audio, Video, Playlists)
│   │   ├── now_playing_screen.dart # Core audio interface with circular rotating covers
│   │   ├── video_player_screen.dart# Fullscreen gestures-based video screen
│   │   └── splash_screen.dart      # Flutter Animate shimmer launch sequence
│   ├── services/              # API and hardware integration layers
│   │   ├── audio_handler.dart      # Custom BaseAudioHandler wrapping media_kit player
│   │   ├── storage_service.dart    # Hive boxes controller and read/write caches
│   │   └── video_service.dart      # Individual video player instantiator
│   └── main.dart              # Service registry, Providers initialisation & Root App entry
└── pubspec.yaml               # Flutter package configuration dependencies
```

---

## 🎨 Visual Design & UI Experience

SoftPlayer is designed to feel alive, modern, and premium, utilizing cutting-edge mobile UI paradigms:

- **Dynamic Glassmorphism**: Cards, controllers, and dialog overlays dynamically adjust their opacity and drop shadows based on light or dark modes. This creates clear spatial depth without visual clutter.
- **Artwork-Driven Contextual Themes**: The app extracts dominant color palettes from active album art/video thumbnails in real-time, automatically updating the ambient background gradients and accent highlights to match the current media's vibe.
- **Fluid Micro-Animations**: Interactivity is heightened with responsive spring physical properties, sliding navigation bars, pulsing track progress, and rotating record cover graphics that pause/spin in sync with playback states.
- **Contrast-Aware Logo Branding**: The circular app logo card dynamically shifts colors (`Color(0xFF15151A)` dark slate in dark mode, `Color(0xFFE5DFD5)` warm grey in light mode) with custom adaptive borders, ensuring the white, silver, and red elements of the branding are perfectly visible and pop in all lighting environments.

---

## 🚀 Key Functional Modules

### 1. High-Performance Audio Engine
- **Powered by `media_kit` and `audio_service`**, supporting low-latency playback of diverse formats (`MP3`, `M4A`, `FLAC`, `WAV`, etc.).
- Operates in an OS-level foreground service, ensuring persistent audio streams even when the screen is locked or another application is active.
- Integrated system notification controls, media center buttons, and lock screen commands.

### 2. Multi-Band Equalizer & Effects
- Uses native FFmpeg audio filters (`af` property) inside `media_kit` to achieve hardware-level signal adjustments.
- Features a built-in 10-band interactive frequency equalizer with custom Bezier curve visual painting (`CustomPainter`).
- Supports standard presets (Flat, Pop, Rock, Jazz, Classical, Bass Boost) and custom drag-based adjustments.

### 3. Integrated Video Player
- Supports high-performance video rendering with dynamic aspect ratio fitting (e.g., fit, stretch, fill, crop).
- Integrated on-screen swipe gestures for real-time volume adjustment (right-side vertical swipe) and brightness control (left-side vertical swipe).
- Double-tap forward/rewind (10-second seek increments) and screen-lock options to prevent accidental taps during playback.
- Features a Picture-in-Picture (PiP) mini-overlay.

### 4. Smart Playlist & Library System
- Automatically indexes offline directories. Audio indexing is handled by `on_audio_query` metadata scanners; Video catalogs are indexed via `photo_manager` with asynchronous thumbnail rendering using `get_thumbnail_video`.
- Supports custom playlists, smart statistics logging (total listen count, library summaries, last played timestamps), and deep-search filters.
- Quick batch operations (batch add to playlists, batch favorite, or batch delete files) for efficient library management.

### 5. Onboarding Fallback
- When the app is opened for the first time without any local media files, SoftPlayer automatically populates the home screen with high-quality remote template media (3 streaming audio tracks and 2 video files) to instantly demonstrate playback capabilities.

---

## 🔒 Privacy & Security Model (Offline First)

SoftPlayer is designed under a **Zero-Telemetry, Offline-First** philosophy:

- **Strict Local Processing**: No audio tracks, video clips, or search queries are transmitted to external servers. All operations—including metadata parsing, equalizer processing, and thumbnail rendering—occur locally on the device's CPU/GPU.
- **No User Analytics**: The application contains no advertising SDKs, tracking pixels, or behavior monitoring tools.
- **Isolated Preferences Database**: User configurations, playlists, and settings are saved securely within the app sandbox using Hive (a high-performance, key-value storage engine). Cache databases (e.g., video thumbnails) are stored privately and can be manually cleared inside the settings screen.

---

## 📋 Permissions Specification & Justification

To provide seamless media indexing and playback, SoftPlayer requests specific system permissions during runtime. Each permission is critical for publishing review compliance:

### 🤖 Android Permissions
- `android.permission.READ_MEDIA_AUDIO` / `android.permission.READ_MEDIA_VIDEO` / `android.permission.READ_MEDIA_IMAGES` *(Android 13+)*:
  - **Justification**: Permits the app to read, scan, and extract tags (title, artist, album, duration) and embedded cover images of local audio/video media files stored on the device.
- `android.permission.READ_EXTERNAL_STORAGE` / `android.permission.WRITE_EXTERNAL_STORAGE` *(Android 12 and below)*:
  - **Justification**: Enables older Android versions to scan local folders for music and support physical file deletion commands initiated by the user.
- `android.permission.FOREGROUND_SERVICE` & `android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK` *(Android 14+)*:
  - **Justification**: Mandatory to run the audio player engine as a background service with a persistent playback notification controller.
- `android.permission.WAKE_LOCK`:
  - **Justification**: Prevents the operating system from entering deep sleep mode and cutting off background music streams.
- `android.permission.INTERNET`:
  - **Justification**: Solely used to let users stream remote URL links that they manually input. The app does not perform background analytic connections.

### 🍎 iOS Permissions
- `NSAppleMusicUsageDescription` *(Media Library)*:
  - **Justification**: Allows the application to scan, query, and play local audio files stored in your Apple Music or Local Library folders.
- `NSPhotoLibraryUsageDescription` *(Photo Library)*:
  - **Justification**: Enables the app to load and play local video files recorded or saved in the Camera Roll.


