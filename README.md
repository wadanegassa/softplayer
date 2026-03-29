# SoftPlayer

Flutter **stable** app. The repo pins a Flutter SDK with **[FVM](https://fvm.app)** so everyone (you and collaborators) uses the **same version**.

Pinned version: **3.35.7** (Dart 3.9.x, matches `pubspec.yaml` SDK constraint). Bump it in `.fvm/fvm_config.json` when you intentionally upgrade Flutter.

## One-time setup (each machine)

1. Install FVM: [fvm.app](https://fvm.app/docs/getting_started/installation)
2. Clone the repo and open the project folder.

## Every clone / new teammate

```bash
cd softplayer
fvm install          # reads .fvm/fvm_config.json and installs that SDK
fvm flutter pub get
fvm flutter run
```

Use **`fvm flutter …`** for all Flutter commands (`build`, `test`, `pub`, etc.) so you don’t accidentally use a different global Flutter.

## Editors

- **VS Code / Cursor**: `.vscode/settings.json` points Dart at `.fvm/flutter_sdk` after `fvm install`.
- **Android Studio**: *Languages & Frameworks → Flutter* → set **Flutter SDK path** to  
  `<project>/softplayer/.fvm/flutter_sdk` (create it with `fvm install` first).

## Changing the Flutter version (team decision)

1. Edit `.fvm/fvm_config.json` → `flutterSdkVersion` (e.g. `"3.35.8"`).
2. Run `fvm install` and fix any breakages.
3. Commit `fvm_config.json` so others get the same SDK.
