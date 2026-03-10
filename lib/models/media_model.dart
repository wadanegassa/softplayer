import 'package:hive/hive.dart';

part 'media_model.g.dart';

@HiveType(typeId: 0)
class MediaModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String artist;

  @HiveField(3)
  final String album;

  @HiveField(4)
  final String path;

  @HiveField(5)
  final String? artPath;

  @HiveField(6)
  final int durationMs;

  @HiveField(7)
  final bool isVideo;

  @HiveField(8)
  int playCount;

  @HiveField(9)
  DateTime? lastPlayed;

  @HiveField(10)
  bool isFavorite;

  @HiveField(11)
  final String? folder;

  MediaModel({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.path,
    this.artPath,
    required this.durationMs,
    this.isVideo = false,
    this.playCount = 0,
    this.lastPlayed,
    this.isFavorite = false,
    this.folder,
  });

  Duration get duration => Duration(milliseconds: durationMs);

  factory MediaModel.fromMap(Map<String, dynamic> map) {
    return MediaModel(
      id: map['id'] as String,
      title: map['title'] as String,
      artist: map['artist'] as String,
      album: map['album'] as String,
      path: map['path'] as String,
      artPath: map['artPath'] as String?,
      durationMs: map['durationMs'] as int,
      isVideo: map['isVideo'] as bool? ?? false,
      playCount: map['playCount'] as int? ?? 0,
      lastPlayed: map['lastPlayed'] != null ? DateTime.fromMillisecondsSinceEpoch(map['lastPlayed'] as int) : null,
      isFavorite: map['isFavorite'] as bool? ?? false,
      folder: map['folder'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'path': path,
      'artPath': artPath,
      'durationMs': durationMs,
      'isVideo': isVideo,
      'playCount': playCount,
      'lastPlayed': lastPlayed?.millisecondsSinceEpoch,
      'isFavorite': isFavorite,
      'folder': folder,
    };
  }
}
