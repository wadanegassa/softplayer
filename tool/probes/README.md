# Developer probes

Small, throwaway entry points used while developing SoftPlayer's media
indexing. They are **not** part of the app and **not** part of the automated
test suite (real tests live in [`test/`](../../test)).

Each probe has its own `main()` and talks to real device APIs, so run it on a
connected Android device or emulator that has some media on it:

```bash
flutter run -t tool/probes/<probe>.dart
```

| Probe | What it checks |
| --- | --- |
| `on_audio_query_smoke.dart` | The `on_audio_query` plugin can be constructed on the device. |
| `audio_permission_probe.dart` | Requests media permission and logs how many audio tracks `on_audio_query` can see. |
| `audio_filter_query_probe.dart` | Runs `queryWithFilters` and prints the first few matches, useful for debugging search. |

Feel free to add a probe when you are investigating a platform plugin, but keep
anything that should run in CI as a proper test under `test/`.
