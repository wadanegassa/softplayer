# Contributing to SoftPlayer

First of all, thank you for taking the time to contribute! 🎧

SoftPlayer is an offline-first music and video player built with Flutter. Every
kind of contribution helps: bug reports, feature ideas, documentation fixes,
translations, design feedback and code.

This guide explains how to get the project running, how we work, and what we
look for in a pull request. Please read it before opening an issue or PR.

## Table of contents

- [Code of conduct](#code-of-conduct)
- [Ways to contribute](#ways-to-contribute)
- [Reporting bugs](#reporting-bugs)
- [Suggesting features](#suggesting-features)
- [Development setup](#development-setup)
- [Project layout](#project-layout)
- [Coding guidelines](#coding-guidelines)
- [Commit messages](#commit-messages)
- [Branches and pull requests](#branches-and-pull-requests)
- [Working on the landing page](#working-on-the-landing-page)
- [Security issues](#security-issues)
- [License](#license)

## Code of conduct

This project follows the [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md).
By taking part, you agree to uphold it. Please report unacceptable behaviour as
described in that document.

## Ways to contribute

- **Report a bug** you hit while using the app.
- **Suggest a feature** or an improvement to an existing one.
- **Improve the docs**: the README, this guide, code comments.
- **Fix an issue**: look for issues labelled
  [`good first issue`](https://github.com/wadanegassa/softplayer/labels/good%20first%20issue)
  or [`help wanted`](https://github.com/wadanegassa/softplayer/labels/help%20wanted).
- **Review pull requests** and test them on your own device.
- **Share the app** and leave a review on
  [Google Play](https://play.google.com/store/apps/details?id=com.wadanegassa.softplayer).

If you plan a larger change (a new screen, a new dependency, a change to how
media is indexed or stored), please **open an issue first** so we can agree on
the approach before you spend time on it.

## Reporting bugs

Before you open a bug report:

1. Make sure you are on the latest version of the app or of the `main` branch.
2. Search [existing issues](https://github.com/wadanegassa/softplayer/issues)
   to see whether it has already been reported.

Then open a new issue with the **Bug report** template and include:

- what you did, what you expected, and what actually happened,
- clear steps to reproduce,
- your device model, OS version and app version (Settings → About SoftPlayer),
- the media format involved (for example FLAC, MKV, MP4) if relevant,
- screenshots, a screen recording or logs (`flutter logs` / `adb logcat`) if you
  have them.

Please **do not attach personal media files** to issues. A description of the
format, codec and size is enough.

## Suggesting features

Open an issue with the **Feature request** template. Describe the problem you
want solved, not only the solution, and explain who it helps. Mock-ups and
references to other apps are welcome.

SoftPlayer is built around a few principles, so proposals are more likely to be
accepted when they respect them:

- **Offline first**: the app must work fully without a network connection.
- **Privacy by design**: no analytics, ads, trackers or account requirements.
- **Polished and fluid**: changes should feel at home in the existing design.

## Development setup

### Prerequisites

| Tool | Version | Notes |
| --- | --- | --- |
| [Flutter](https://docs.flutter.dev/get-started/install) | **3.35.7** (stable) | Pinned in `.fvm/fvm_config.json` |
| [FVM](https://fvm.app/) | latest | Recommended, so you use the exact pinned Flutter |
| Dart | bundled with Flutter | SDK constraint `>=3.9.0 <4.0.0` |
| Android Studio / Android SDK | recent | For Android builds and emulators |
| Xcode | recent | Only for iOS / macOS builds (macOS host required) |
| Node.js | 18+ | Only for the landing page |

### Get the code

```bash
# 1. Fork the repository on GitHub, then clone your fork
git clone https://github.com/<your-username>/softplayer.git
cd softplayer

# 2. Add the original repository as "upstream" to stay in sync
git remote add upstream https://github.com/wadanegassa/softplayer.git
```

### Install the pinned Flutter version and dependencies

```bash
fvm install          # installs the Flutter version from .fvm/fvm_config.json
fvm flutter pub get
```

Not using FVM? Make sure `flutter --version` reports 3.35.x and drop the `fvm`
prefix from every command in this guide.

### Run the app

SoftPlayer reads media from the device, so use a **real device or an emulator
that has some audio and video files on it**:

```bash
fvm flutter devices    # list connected devices
fvm flutter run        # build and run in debug mode
```

### Code generation

The Hive model adapter (`lib/models/media_model.g.dart`) is generated. If you
change `lib/models/media_model.dart`, regenerate it:

```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

Commit the regenerated `.g.dart` file together with the model change.

### App icons

Launcher icons are generated from `assets/app_icon.png` using
`flutter_launcher_icons.yaml`:

```bash
fvm dart run flutter_launcher_icons
```

### Before you push

Run the same checks as CI:

```bash
fvm dart format lib test tool
fvm flutter analyze
fvm flutter test
```

## Project layout

```
lib/
├── core/        # Theme, layout helpers and shared UI behaviour
├── models/      # Hive data models (and generated adapters)
├── providers/   # ChangeNotifier state: player, playlists, video, theme, selection
├── screens/     # Full-screen pages (home, now playing, libraries, settings, ...)
├── services/    # Audio handler, storage, lyrics, home widget, "open with" handling
├── widgets/     # Reusable UI components (mini players, tiles, sheets, ...)
└── main.dart    # App entry point and provider wiring
test/            # Automated tests
tool/probes/     # Manual, device-only scripts used while developing
landing_page/    # React + Vite marketing site
docs/            # Store listing copy and documentation assets
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for how these pieces fit
together.

## Coding guidelines

- **Format** all Dart code with `dart format` (default settings).
- **Keep the analyzer clean.** `flutter analyze` should report no new errors or
  warnings. Rules come from `package:flutter_lints` via `analysis_options.yaml`.
- **Follow the existing structure.** State lives in `providers/`, platform and
  storage work in `services/`, and UI in `screens/` and `widgets/`. Avoid
  putting business logic directly in widgets.
- **Name files in `snake_case`** and classes in `UpperCamelCase`, as usual in Dart.
- **Prefer small, focused widgets** over very large `build` methods.
- **Keep it offline.** Do not add network calls, analytics or tracking SDKs.
- **Be careful with new dependencies.** Explain in your PR why a new package is
  needed, and prefer well-maintained packages from [pub.dev](https://pub.dev/).
- **Test what you can.** Add or update tests in `test/` for logic you change.
  For UI changes, include screenshots or a short recording in the PR.
- **Check both themes.** UI changes should look right in light and dark mode
  and with different accent colors.

## Commit messages

We use [Conventional Commits](https://www.conventionalcommits.org/), which you
will already see throughout the history:

```
<type>(<optional scope>): <short summary in the imperative mood>

<optional body explaining what changed and why>
```

Common types:

| Type | Use it for |
| --- | --- |
| `feat` | A new feature |
| `fix` | A bug fix |
| `docs` | Documentation only |
| `style` | Formatting, no code change |
| `refactor` | Code change that neither fixes a bug nor adds a feature |
| `perf` | Performance improvement |
| `test` | Adding or fixing tests |
| `chore` | Tooling, dependencies, housekeeping |
| `ci` | Continuous integration changes |

Examples: `feat(video): add subtitle track picker`,
`fix(splash): mark Open with UI ready after navigation`.

Keep each commit focused on one logical change.

## Branches and pull requests

1. **Sync with upstream** before you start:
   ```bash
   git checkout main
   git pull upstream main
   ```
2. **Create a branch** with a descriptive name, for example
   `feat/playlist-export` or `fix/pip-mini-player`.
3. **Make your changes** in small, focused commits.
4. **Run the checks** listed under [Before you push](#before-you-push).
5. **Push** to your fork and **open a pull request** against `main`.
6. **Fill in the PR template**: what changed, why, how you tested it, and
   screenshots for UI changes. Link the issue it closes (`Closes #123`).
7. **Respond to review.** Maintainers may ask for changes; push new commits to
   the same branch and the PR updates automatically.

A pull request is ready to merge when CI passes, it has been reviewed and
approved, and any discussion has been resolved.

## Working on the landing page

The marketing site lives in [`landing_page/`](landing_page/):

```bash
cd landing_page
npm ci
npm run dev
```

Run `npm run lint` and `npm run build` before opening a PR. See
[landing_page/README.md](landing_page/README.md) for details.

## Security issues

Please **do not** report security vulnerabilities in public issues. Follow the
process in [SECURITY.md](SECURITY.md) instead.

## License

By contributing to SoftPlayer, you agree that your contributions will be
licensed under the [MIT License](LICENSE) that covers the project.
