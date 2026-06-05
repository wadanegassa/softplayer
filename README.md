# SoftPlayer

**SoftPlayer** is an aesthetics-first, high-fidelity local media player for Android and iOS devices. Built using Flutter, it is designed from the ground up to deliver a premium, fluid, and completely offline-first listening and viewing experience.

---

## 🎨 Design & Visual Philosophy

SoftPlayer is designed to feel alive, modern, and premium, utilizing cutting-edge mobile UI paradigms:

* **Dynamic Glassmorphism**: Cards, controllers, and dialog overlays dynamically adjust their opacity and drop shadows based on light or dark modes. This creates clear spatial depth without visual clutter.
* **Artwork-Driven Contextual Themes**: The app extracts dominant color palettes from active album art/video thumbnails in real-time, automatically updating the ambient background gradients and accent highlights to match the current media's vibe.
* **Fluid Micro-Animations**: Interactivity is heightened with responsive spring physical properties, sliding navigation bars, pulsing track progress, and rotating record cover graphics that pause/spin in sync with playback states.

---

## ✨ Recent Premium Enhancements

* **Animated Launch Sequence**: An immersive animated splash screen that scales, fades, and shimmers the app logo using `flutter_animate` before navigating to the main screen with a smooth transition.
* **Instant Demo Library (First Launch)**: When the app is opened for the first time without any local media files, SoftPlayer automatically populates the home screen with high-quality remote template media (3 streaming audio tracks and 2 video files) to instantly demonstrate playback capabilities.
* **Universal Remote Streaming Support**: The audio engine (`just_audio`) and video player engine (`video_player`) both support playing remote URL streams transparently (`http://` and `https://`), including auto-caching and lazy network thumbnail fetching.
* **Contrast-Aware Logo Branding**: The circular app logo card dynamically shifts colors (`Color(0xFF15151A)` dark slate in dark mode, `Color(0xFFE5DFD5)` warm grey in light mode) with custom adaptive borders, ensuring the white, silver, and red elements of the branding are perfectly visible and pop in all lighting environments.

---

## 🚀 Key Functional Modules

### 1. High-Performance Audio Engine
* Powered by `just_audio` and `audio_service`, supporting low-latency playback of diverse formats (`MP3`, `M4A`, `FLAC`, `WAV`, etc.).
* Operates in a background foreground service, ensuring persistent audio streams even when the screen is locked or another application is active.
* Full OS-level system notification controls, media center buttons, and lock screen integration.

### 2. Multi-Band Equalizer & Effects
* Features a built-in Android frequency equalizer with customizable bands.
* Supports standard presets (Pop, Rock, Jazz, Classical, Dance, Heavy Metal, Normal) and customized frequency sliders.
* Enhances audio output using dedicated virtualizer and bass boost effects.

### 3. Integrated Video Player
* Supports high-performance video rendering with dynamic aspect ratio fitting (e.g., fit, stretch, fill, crop).
* Integrated on-screen swipe gestures for real-time volume adjustment (right-side vertical swipe) and brightness control (left-side vertical swipe).
* Double-tap forward/rewind (10-second seek increments) and screen-lock options to prevent accidental taps during playback.
* Features a Picture-in-Picture (PiP) mini-overlay.

### 4. Smart Playlist & Library System
* Automatically indexes offline directories using fast media queries.
* Supports custom playlists, smart statistics logging (total listen count, library summaries), and deep-search filters.
* Quick batch operations (batch add to playlists, batch favorite, or batch delete files) for efficient library management.

---

## 🔒 Privacy & Security Model (Offline First)

SoftPlayer is designed under a **Zero-Telemetry, Offline-First** philosophy:

* **Strict Local Processing**: No audio tracks, video clips, or search queries are transmitted to external servers. All operations—including metadata parsing, equalizer processing, and thumbnail rendering—occur locally on the device's CPU/GPU.
* **No User Analytics**: The application contains no advertising SDKs, tracking pixels, or behavior monitoring tools.
* **Isolated Preferences Database**: User configurations, playlists, and settings are saved securely within the app sandbox using Hive (a high-performance, key-value storage engine). Cache databases (e.g., video thumbnails) are stored privately and can be manually cleared inside the settings screen.

---

## 📋 Permissions Specification & Justification

To provide seamless media indexing and playback, SoftPlayer requests specific system permissions during runtime. Each permission is critical for publishing review compliance:

### 🤖 Android Permissions
* `android.permission.READ_MEDIA_AUDIO` / `android.permission.READ_MEDIA_VIDEO` / `android.permission.READ_MEDIA_IMAGES` *(Android 13+)*:
  * **Justification**: Permits the app to read, scan, and extract tags (title, artist, album, duration) and embedded cover images of local audio/video media files stored on the device.
* `android.permission.READ_EXTERNAL_STORAGE` / `android.permission.WRITE_EXTERNAL_STORAGE` *(Android 12 and below)*:
  * **Justification**: Enables older Android versions to scan local folders for music and support physical file deletion commands initiated by the user.
* `android.permission.FOREGROUND_SERVICE` & `android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK` *(Android 14+)*:
  * **Justification**: Mandatory to run the audio player engine as a background service with a persistent playback notification controller.
* `android.permission.WAKE_LOCK`:
  * **Justification**: Prevents the operating system from entering deep sleep mode and cutting off background music streams.
* `android.permission.INTERNET`:
  * **Justification**: Solely used to let users stream remote URL links that they manually input. The app does not perform background analytic connections.

### 🍎 iOS Permissions
* `NSAppleMusicUsageDescription` *(Media Library)*:
  * **Justification**: Allows the application to scan, query, and play local audio files stored in your Apple Music or Local Library folders.
* `NSPhotoLibraryUsageDescription` *(Photo Library)*:
  * **Justification**: Enables the app to load and play local video files recorded or saved in the Camera Roll.

---

## 🌐 Web Landing Page

SoftPlayer includes a clean, professional React-based landing page located in the [landing_page/](file:///home/pro/projects/flutter/softplayer/landing_page) directory.

### Features
* **Adaptive Theme Toggle**: Match the dark/light experience of the mobile player.
* **Interactive Simulator**: A fully functional device simulator letting visitors preview the Now Playing screen (with dynamic album-art theme extraction), test gestures, and drag the Equalizer sliders to see immediate UI response.
* **Responsive Layout**: Designed with fluid Vanilla CSS, optimizing spacing and typography across mobile, tablet, and desktop viewports.
* **SEO & Accessibility**: Fully semantic markup, Google Font integration, meta tags, and descriptive IDs for automation.

### Build and Run
To run or build the landing page locally:
```bash
cd landing_page
npm install
npm run dev   # Run the development server
npm run build # Build the production-ready static assets in landing_page/dist/
```

