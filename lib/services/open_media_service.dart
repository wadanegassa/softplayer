import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class OpenedMedia {
  final String path;
  final String title;
  final String? mimeType;
  final bool isVideo;

  const OpenedMedia({
    required this.path,
    required this.title,
    this.mimeType,
    required this.isVideo,
  });

  factory OpenedMedia.fromMap(Map<dynamic, dynamic> map) {
    final path = map['path'] as String? ?? '';
    final mimeType = map['mimeType'] as String?;
    final title = (map['title'] as String?)?.trim();
    final explicitVideo = map['isVideo'] as bool?;
    final isVideo = explicitVideo ??
        ((mimeType?.startsWith('video/') ?? false) || _looksLikeVideo(path));

    return OpenedMedia(
      path: path,
      title: (title == null || title.isEmpty) ? _fallbackTitle(path) : title,
      mimeType: mimeType,
      isVideo: isVideo,
    );
  }

  static bool _looksLikeVideo(String path) {
    final ext = path.split('.').last.toLowerCase();
    const videoExts = {
      '3g2', '3gp', 'avi', 'flv', 'm2ts', 'm4v', 'mkv', 'mov', 'mp4',
      'mpeg', 'mpg', 'mts', 'ogv', 'ts', 'webm', 'wmv',
    };
    return videoExts.contains(ext);
  }

  static String _fallbackTitle(String path) {
    final name = path.split(Platform.pathSeparator).last;
    final dot = name.lastIndexOf('.');
    if (dot > 0) return name.substring(0, dot);
    return name.isEmpty ? 'Opened media' : name;
  }
}

/// Receives Android ACTION_VIEW ("Open with") intents for audio/video files.
class OpenMediaService {
  OpenMediaService._();

  static final OpenMediaService instance = OpenMediaService._();

  static const _methodChannel =
      MethodChannel('com.wadanegassa.softplayer/open_media');
  static const _eventChannel =
      EventChannel('com.wadanegassa.softplayer/open_media_events');

  final _controller = StreamController<OpenedMedia>.broadcast();
  final _readyCompleter = Completer<void>();
  StreamSubscription<dynamic>? _eventSub;
  bool _started = false;
  bool _openedFromExternal = false;
  OpenedMedia? _initialMedia;

  Stream<OpenedMedia> get stream => _controller.stream;

  /// True when the app was launched by opening a media file.
  bool get openedFromExternal => _openedFromExternal;

  /// Completes once the splash has handed off to the main UI.
  Future<void> get whenUiReady => _readyCompleter.future;

  /// Call after navigating past the splash screen.
  void markUiReady() {
    if (!_readyCompleter.isCompleted) {
      _readyCompleter.complete();
    }
  }

  /// Cold-start media, if any. Cleared after the first take.
  OpenedMedia? takeInitialMedia() {
    final media = _initialMedia;
    _initialMedia = null;
    return media;
  }

  Future<void> start() async {
    if (_started || kIsWeb || !Platform.isAndroid) return;
    _started = true;

    _eventSub = _eventChannel.receiveBroadcastStream().listen(
      (event) {
        final media = _parse(event);
        if (media != null) _controller.add(media);
      },
      onError: (Object e) => debugPrint('OpenMediaService stream error: $e'),
    );

    try {
      final initial = await _methodChannel.invokeMethod<dynamic>('getInitialMedia');
      final media = _parse(initial);
      if (media != null) {
        _openedFromExternal = true;
        _initialMedia = media;
      }
    } catch (e) {
      debugPrint('OpenMediaService getInitialMedia error: $e');
    }
  }

  OpenedMedia? _parse(dynamic raw) {
    if (raw is! Map) return null;
    final media = OpenedMedia.fromMap(raw);
    if (media.path.isEmpty) return null;
    return media;
  }

  Future<void> dispose() async {
    await _eventSub?.cancel();
    await _controller.close();
  }
}
