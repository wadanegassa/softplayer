import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import '../models/media_model.dart';

/// Updates SoftPlayer's Android home-screen widget with Now Playing info.
class MediaWidgetService {
  static const androidName = 'SoftPlayerWidgetProvider';
  static bool _ready = false;

  static Future<void> init() async {
    if (kIsWeb) return;
    try {
      await HomeWidget.setAppGroupId('com.wadanegassa.softplayer');
      _ready = true;
    } catch (e) {
      debugPrint('MediaWidgetService init: $e');
    }
  }

  static Future<void> updateNowPlaying(MediaModel? media, {bool playing = false}) async {
    if (!_ready) return;
    try {
      await HomeWidget.saveWidgetData<String>(
        'title',
        media?.title ?? 'SoftPlayer',
      );
      await HomeWidget.saveWidgetData<String>(
        'artist',
        media == null
            ? 'Nothing playing'
            : (media.artist.isEmpty ? 'Unknown Artist' : media.artist),
      );
      await HomeWidget.saveWidgetData<bool>('playing', playing);
      await HomeWidget.updateWidget(androidName: androidName);
    } catch (e) {
      debugPrint('MediaWidgetService update: $e');
    }
  }
}
