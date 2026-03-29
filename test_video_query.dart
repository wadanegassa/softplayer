import 'package:flutter/widgets.dart';
import 'package:on_audio_query/on_audio_query.dart';

/// on_audio_query is for audio tracks only; use photo_manager for gallery video.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final audioQuery = OnAudioQuery();
  final hasPermission = await audioQuery.checkAndRequest(retryRequest: true);
  if (hasPermission) {
    final songs = await audioQuery.querySongs();
    debugPrint('Found ${songs.length} audio tracks.');
  }
}
