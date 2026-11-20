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

  @HiveField(12)
  final int size;

  /// When the file was first added / downloaded (for "Last Added" sort).
  @HiveField(13)
  final DateTime? dateAdded;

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
    this.size = 0,
    this.dateAdded,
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
      size: map['size'] as int? ?? 0,
      dateAdded: map['dateAdded'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dateAdded'] as int)
          : null,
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
      'size': size,
      'dateAdded': dateAdded?.millisecondsSinceEpoch,
    };
  }
  MediaModel copyWith({
    String? id,
    String? title,
    String? artist,
    String? album,
    String? path,
    String? artPath,
    int? durationMs,
    bool? isVideo,
    int? playCount,
    DateTime? lastPlayed,
    bool? isFavorite,
    String? folder,
    int? size,
    DateTime? dateAdded,
  }) {
    return MediaModel(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      path: path ?? this.path,
      artPath: artPath ?? this.artPath,
      durationMs: durationMs ?? this.durationMs,
      isVideo: isVideo ?? this.isVideo,
      playCount: playCount ?? this.playCount,
      lastPlayed: lastPlayed ?? this.lastPlayed,
      isFavorite: isFavorite ?? this.isFavorite,
      folder: folder ?? this.folder,
      size: size ?? this.size,
      dateAdded: dateAdded ?? this.dateAdded,
    );
  }

}
