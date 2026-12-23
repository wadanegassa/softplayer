<div align="center">

<img src="assets/app_icon.png" alt="SoftPlayer logo" width="140" height="140" />

# SoftPlayer

**An offline-first music & video player that paints itself with your artwork.**

Beautiful, private and ad-free. Built with Flutter.

<a href="https://play.google.com/store/apps/details?id=com.wadanegassa.softplayer">
  <img src="https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png" alt="Get it on Google Play" height="72" />
</a>

<br />

[![Flutter CI](https://github.com/wadanegassa/softplayer/actions/workflows/flutter-ci.yml/badge.svg)](https://github.com/wadanegassa/softplayer/actions/workflows/flutter-ci.yml)
[![License: MIT](https://img.shields.io/github/license/wadanegassa/softplayer?color=E53935)](LICENSE)
[![Google Play](https://img.shields.io/badge/Google_Play-SoftPlayer-414141?logo=googleplay&logoColor=white)](https://play.google.com/store/apps/details?id=com.wadanegassa.softplayer)
[![Website](https://img.shields.io/badge/website-softplayer-E53935?logo=vercel&logoColor=white)](https://softplayerlandingpage.vercel.app)

[![GitHub stars](https://img.shields.io/github/stars/wadanegassa/softplayer?style=flat&logo=github)](https://github.com/wadanegassa/softplayer/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/wadanegassa/softplayer?style=flat&logo=github)](https://github.com/wadanegassa/softplayer/network/members)
[![GitHub issues](https://img.shields.io/github/issues/wadanegassa/softplayer)](https://github.com/wadanegassa/softplayer/issues)
[![GitHub pull requests](https://img.shields.io/github/issues-pr/wadanegassa/softplayer)](https://github.com/wadanegassa/softplayer/pulls)
[![Contributors](https://img.shields.io/github/contributors/wadanegassa/softplayer)](https://github.com/wadanegassa/softplayer/graphs/contributors)
[![Last commit](https://img.shields.io/github/last-commit/wadanegassa/softplayer)](https://github.com/wadanegassa/softplayer/commits/main)
[![Repo size](https://img.shields.io/github/repo-size/wadanegassa/softplayer)](https://github.com/wadanegassa/softplayer)

[![Flutter](https://img.shields.io/badge/Flutter-3.35.7-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%3E%3D3.9-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS-3DDC84)](#-getting-started)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

[**Download**](https://play.google.com/store/apps/details?id=com.wadanegassa.softplayer) ·
[**Website**](https://softplayerlandingpage.vercel.app) ·
[**Report a bug**](https://github.com/wadanegassa/softplayer/issues/new?template=bug_report.yml) ·
[**Request a feature**](https://github.com/wadanegassa/softplayer/issues/new?template=feature_request.yml) ·
[**Contribute**](CONTRIBUTING.md)

</div>

---

## 📖 Table of contents

- [About](#-about)
- [Screenshots](#-screenshots)
- [Features](#-features)
- [Supported formats](#-supported-formats)
- [Tech stack](#-tech-stack)
- [Architecture](#-architecture)
- [Project structure](#-project-structure)
- [Getting started](#-getting-started)
- [Building for release](#-building-for-release)
- [Landing page](#-landing-page)
- [Permissions](#-permissions)
- [Privacy](#-privacy)
- [Contributing](#-contributing)
- [Community and support](#-community-and-support)
- [Acknowledgements](#-acknowledgements)
- [License](#-license)

## 🎧 About

**SoftPlayer** turns the music and videos already on your phone into a polished,
personal experience, without an internet connection, ads, accounts or tracking.

Every song and video paints the interface with its own colors: SoftPlayer pulls a
palette from the artwork or thumbnail and uses it for gradients, accents and the
glass-like surfaces across the app. Under the hood, a native playback engine
handles almost any audio or video file, keeps playing in the background, and
gives you an equalizer, a sleep timer, lyrics, subtitles and Picture-in-Picture.

SoftPlayer is **free and open source** under the [MIT License](LICENSE), and it is
available now on [Google Play](https://play.google.com/store/apps/details?id=com.wadanegassa.softplayer).

<p align="center">
  <img src="docs/assets/play-store-feature-graphic.png" alt="SoftPlayer feature graphic" width="720" />
</p>

## 📱 Screenshots

<div align="center">

| Home (dark) | Home (light) | Audio library | Now playing |
| :---: | :---: | :---: | :---: |
| <img src="landing_page/public/dark.png" alt="Home screen in dark mode" width="200" /> | <img src="landing_page/public/light.png" alt="Home screen in light mode" width="200" /> | <img src="landing_page/public/audio.png" alt="Audio library with mini player" width="200" /> | <img src="landing_page/public/audioplayer.png" alt="Now playing screen" width="200" /> |

</div>

## ✨ Features

### 🎨 Artwork-driven design
- **Dynamic themes**: colors are extracted from the current album art or video
  thumbnail and applied to backgrounds, accents and controls in real time.
- **Glassmorphic UI** with smooth micro-animations, a rotating artwork disc and a
  beat-style visualizer on the Now Playing screen.
- **Light and dark modes**, a choice of accent colors, and grid or list layouts
  for the libraries.

### 🎵 Audio player
- Background playback with **notification and lock-screen controls**.
- **10-band equalizer** with presets (Flat, Pop, Rock, Jazz, Classical, Bass Boost)
  and custom curves.
- **Sleep timer**, playback **speed** control, **shuffle** and **repeat** modes.
- **Gapless playback** and **crossfade** with an adjustable length.
- **Lyrics** from synced `.lrc` files or plain `.txt` files stored next to the song.
- Browse by **songs, albums, artists and folders**.

### 🎬 Video player
- **Gesture controls**: swipe for volume and brightness, double-tap to seek.
- **Aspect ratio** modes and a **screen lock** to prevent accidental taps.
- **Subtitles** and a **scrub preview** while seeking.
- **Picture-in-Picture** and a mini player so you can keep watching while you browse.

### 📚 Smart library
- **Automatic scanning** of the audio and video on your device.
- **Playlists, favorites and recently played**, plus play counts.
- **Instant search** across your whole library.
- **Batch actions**: select many items to add to a playlist, favorite, share or delete.

### 📲 System integration
- **Open with SoftPlayer** from your file manager or other apps.
- **Android home screen widget** showing what's playing.

### 🔒 Private by design
- Works **100% offline**. No ads, no analytics, no accounts.
- Your library, playlists and settings stay on your device.

## 🎞 Supported formats

Playback is powered by [media_kit](https://pub.dev/packages/media_kit) (libmpv and
FFmpeg), so SoftPlayer handles a very wide range of files. The library scanner
looks for these extensions:

| Type | Extensions |
| --- | --- |
| **Audio** | `mp3`, `m4a`, `aac`, `flac`, `wav`, `ogg`, `opus`, `wma`, `aiff`, `amr` |
| **Video** | `mp4`, `mkv`, `webm`, `mov`, `avi`, `wmv`, `flv`, `3gp`, `ts`, `m2ts`, `mpeg`, `vob` and many more |

## 🛠 Tech stack

| Area | Technology |
| --- | --- |
| Framework | [Flutter](https://flutter.dev) 3.35.7 (pinned with [FVM](https://fvm.app/)), [Dart](https://dart.dev) `>=3.9.0 <4.0.0` |
| Playback engine | [media_kit](https://pub.dev/packages/media_kit), [media_kit_video](https://pub.dev/packages/media_kit_video), [media_kit_libs_video](https://pub.dev/packages/media_kit_libs_video) |
| Background audio | [audio_service](https://pub.dev/packages/audio_service) |
| State management | [provider](https://pub.dev/packages/provider) |
| Local storage | [hive](https://pub.dev/packages/hive), [hive_flutter](https://pub.dev/packages/hive_flutter) |
| Media discovery | [on_audio_query](https://pub.dev/packages/on_audio_query), [photo_manager](https://pub.dev/packages/photo_manager), [get_thumbnail_video](https://pub.dev/packages/get_thumbnail_video) |
| Design & motion | [palette_generator](https://pub.dev/packages/palette_generator), [flutter_animate](https://pub.dev/packages/flutter_animate), [google_fonts](https://pub.dev/packages/google_fonts), [shimmer](https://pub.dev/packages/shimmer) |
| System features | [simple_pip_mode](https://pub.dev/packages/simple_pip_mode), [home_widget](https://pub.dev/packages/home_widget), [screen_brightness](https://pub.dev/packages/screen_brightness), [share_plus](https://pub.dev/packages/share_plus), [permission_handler](https://pub.dev/packages/permission_handler) |
| Landing page | [React 18](https://react.dev) + [Vite 5](https://vite.dev), hosted on [Vercel](https://vercel.com) |
| CI | GitHub Actions (analyze + test, landing page lint + build), Dependabot |

## 🧩 Architecture

SoftPlayer follows a simple layered structure: **screens and widgets** read state
from **providers**, and providers delegate device work to **services**.

```mermaid
flowchart LR
    UI["Screens & widgets"] --> P["Providers<br/>(player, video, playlist, theme, selection)"]
    P --> S["Services<br/>(audio handler, storage, lyrics, open-with, home widget)"]
    S --> D["Device<br/>(media files, Hive, notification, PiP, widget)"]
```

The full walkthrough, including the start-up sequence and what each provider and
service does, is in **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)**.

## 🗂 Project structure

```
softplayer/
├── .github/                 # Issue & PR templates, CI workflows, Dependabot
├── android/                 # Android host app (incl. home screen widget)
├── ios/                     # iOS host app
├── assets/
│   └── app_icon.png         # App logo, used in-app and for launcher icons
├── docs/
│   ├── ARCHITECTURE.md      # How the app is put together
│   ├── assets/              # Images used by the docs / store listing
│   └── store-listing/       # Google Play listing copy
├── landing_page/            # React + Vite marketing website
├── lib/
│   ├── core/                # Theme, layout helpers, scroll behaviour
│   ├── models/              # Hive models (MediaModel + generated adapter)
│   ├── providers/           # App state (ChangeNotifiers)
│   ├── screens/             # Full-screen pages
│   ├── services/            # Playback, storage, lyrics, open-with, widget
│   ├── widgets/             # Reusable UI components
│   └── main.dart            # Entry point and provider wiring
├── test/                    # Automated tests
├── tool/probes/             # Manual, device-only developer scripts
├── web/privacy.html         # Hosted privacy policy
├── linux/ macos/ windows/   # Desktop host projects generated by Flutter
├── flutter_launcher_icons.yaml
├── pubspec.yaml
├── CONTRIBUTING.md · CODE_OF_CONDUCT.md · SECURITY.md · LICENSE
└── README.md
```

## 🚀 Getting started

### Prerequisites

| Tool | Version |
| --- | --- |
| [Flutter](https://docs.flutter.dev/get-started/install) | **3.35.7** stable (see `.fvm/fvm_config.json`) |
| [FVM](https://fvm.app/) | Recommended, to use the pinned Flutter version |
| Android Studio + Android SDK | For Android builds |
| Xcode (macOS only) | For iOS builds |

### 1. Clone the repository

```bash
git clone https://github.com/wadanegassa/softplayer.git
cd softplayer
```

### 2. Install Flutter and dependencies

```bash
fvm install              # installs Flutter 3.35.7
fvm flutter pub get
```

> Not using FVM? Make sure `flutter --version` shows 3.35.x and drop the `fvm`
> prefix from the commands in this README.

### 3. Run the app

SoftPlayer reads media from the device, so use a real phone or an emulator that
has some audio and video files on it.

```bash
fvm flutter devices      # list available devices
fvm flutter run          # debug build on the selected device
```

### Useful commands

| Task | Command |
| --- | --- |
| Static analysis | `fvm flutter analyze` |
| Run tests | `fvm flutter test` |
| Format code | `fvm dart format lib test tool` |
| Regenerate Hive adapters | `fvm dart run build_runner build --delete-conflicting-outputs` |
| Regenerate launcher icons | `fvm dart run flutter_launcher_icons` |

## 📦 Building for release

### Android

Create your own upload keystore and an `android/key.properties` file as described
in the [Flutter Android deployment guide](https://docs.flutter.dev/deployment/android).
Both are git-ignored and must **never** be committed.

```bash
fvm flutter build appbundle --release   # .aab for Google Play
fvm flutter build apk --release         # .apk for direct installs
```

### iOS

Open `ios/Runner.xcworkspace` in Xcode, set your signing team, then:

```bash
fvm flutter build ipa --release
```

See the [Flutter iOS deployment guide](https://docs.flutter.dev/deployment/ios)
for details.

## 🌐 Landing page

The marketing site at [softplayerlandingpage.vercel.app](https://softplayerlandingpage.vercel.app)
lives in [`landing_page/`](landing_page/):

```bash
cd landing_page
npm ci
npm run dev
```

More details in [landing_page/README.md](landing_page/README.md).

## 🔐 Permissions

SoftPlayer only asks for what it needs to find and play your media.

**Android**

| Permission | Why |
| --- | --- |
| `READ_MEDIA_AUDIO`, `READ_MEDIA_VIDEO`, `READ_MEDIA_IMAGES` (Android 13+) | Find your audio and video files and read their embedded artwork. |
| `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE` (Android 12 and below) | Scan media folders and delete files when you ask to. |
| `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK` | Keep playing in the background with a media notification. |
| `WAKE_LOCK` | Stop playback from cutting out while the screen is off. |
| `INTERNET` | Only to play media from a link you open. Nothing is uploaded. |

**iOS**

| Key | Why |
| --- | --- |
| `NSAppleMusicUsageDescription` | Access your media library to play audio files. |
| `NSPhotoLibraryUsageDescription` | Access your photo library to play video files. |

## 🛡 Privacy

SoftPlayer has **no analytics, no ads, no trackers and no accounts**. Media
scanning, thumbnails, the equalizer and your preferences are all handled on the
device, and your library data is stored locally with Hive. Read the full
[privacy policy](web/privacy.html).

## 🤝 Contributing

Contributions of all kinds are welcome: bug reports, ideas, docs and code. 💙

1. Read the **[contribution guide](CONTRIBUTING.md)** and our
   **[code of conduct](CODE_OF_CONDUCT.md)**.
2. Look for issues labelled
   [`good first issue`](https://github.com/wadanegassa/softplayer/labels/good%20first%20issue)
   or [`help wanted`](https://github.com/wadanegassa/softplayer/labels/help%20wanted),
   or open a new one to discuss your idea.
3. Fork the repo, create a branch, make your change, and open a pull request.

Found a security issue? Please follow the **[security policy](SECURITY.md)**
instead of opening a public issue.

### Contributors

Thanks to everyone who has helped build SoftPlayer!

<a href="https://github.com/wadanegassa/softplayer/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=wadanegassa/softplayer" alt="SoftPlayer contributors" />
</a>

## 💬 Community and support

- 🐞 **Bugs and feature requests**: [GitHub Issues](https://github.com/wadanegassa/softplayer/issues)
- ⭐ **Like SoftPlayer?** Star the repo and leave a review on
  [Google Play](https://play.google.com/store/apps/details?id=com.wadanegassa.softplayer).

### Star history

<a href="https://star-history.com/#wadanegassa/softplayer&Date">
  <img src="https://api.star-history.com/svg?repos=wadanegassa/softplayer&type=Date" alt="Star history chart" width="600" />
</a>

## 🙏 Acknowledgements

SoftPlayer stands on the shoulders of great open-source work, especially
[Flutter](https://flutter.dev), [media_kit](https://github.com/media-kit/media-kit),
[audio_service](https://github.com/ryanheise/audio_service),
[Hive](https://github.com/isar/hive), [provider](https://github.com/rrousselGit/provider)
and every other package listed in [`pubspec.yaml`](pubspec.yaml).

## 📄 License

SoftPlayer is released under the **[MIT License](LICENSE)**.
Copyright © 2026 Wada Negassa and SoftPlayer contributors.

<div align="center">

Made with ❤️ and Flutter by [@wadanegassa](https://github.com/wadanegassa) and contributors.

[⬆ Back to top](#softplayer)

</div>
