// ignore_for_file: avoid_print
import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final audioQuery = OnAudioQuery();
  var permission = await audioQuery.permissionsStatus();
  if (!permission) {
    await audioQuery.permissionsRequest();
  }

  print("Querying all with filters...");
  try {
    List<dynamic> results = await audioQuery.queryWithFilters(
      "mp4",
      WithFiltersType.AUDIOS,
      args: AudiosArgs.DISPLAY_NAME,
    );
    print("Found ${results.length} items.");
    for (var i = 0; i < (results.length > 5 ? 5 : results.length); i++) {
      print(results[i]);
    }
  } catch (e) {
    print("Error: $e");
  }
}
