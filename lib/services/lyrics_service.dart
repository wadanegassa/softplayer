import 'dart:io';

class LyricLine {
  final Duration time;
  final String text;

  const LyricLine({required this.time, required this.text});
}

class LyricsResult {
  final List<LyricLine> lines;
  final bool isSynced;

  const LyricsResult({required this.lines, required this.isSynced});

  bool get isEmpty => lines.isEmpty;
}

/// Loads sidecar `.lrc` files next to the media, or plain `.txt` lyrics.
class LyricsService {
  static Future<LyricsResult> loadForPath(String mediaPath) async {
    final base = mediaPath.replaceAll(RegExp(r'\.[^.]+$'), '');
    final lrc = File('$base.lrc');
    final txt = File('$base.txt');

    if (await lrc.exists()) {
      return _parseLrc(await lrc.readAsString());
    }
    if (await txt.exists()) {
      final text = await txt.readAsString();
      final lines = text
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .map((l) => LyricLine(time: Duration.zero, text: l))
          .toList();
      return LyricsResult(lines: lines, isSynced: false);
    }
    return const LyricsResult(lines: [], isSynced: false);
  }

  static LyricsResult _parseLrc(String raw) {
    final regex = RegExp(r'\[(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?\](.*)');
    final lines = <LyricLine>[];

    for (final line in raw.split('\n')) {
      final match = regex.firstMatch(line.trim());
      if (match == null) continue;
      final minutes = int.parse(match.group(1)!);
      final seconds = int.parse(match.group(2)!);
      final frac = match.group(3);
      int ms = 0;
      if (frac != null) {
        final padded = frac.padRight(3, '0').substring(0, 3);
        ms = int.parse(padded);
      }
      final text = match.group(4)?.trim() ?? '';
      if (text.isEmpty) continue;
      lines.add(
        LyricLine(
          time: Duration(minutes: minutes, seconds: seconds, milliseconds: ms),
          text: text,
        ),
      );
    }

    lines.sort((a, b) => a.time.compareTo(b.time));
    return LyricsResult(lines: lines, isSynced: lines.isNotEmpty);
  }

  static int activeIndex(List<LyricLine> lines, Duration position) {
    if (lines.isEmpty) return -1;
    var idx = 0;
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].time <= position) {
        idx = i;
      } else {
        break;
      }
    }
    return idx;
  }
}
