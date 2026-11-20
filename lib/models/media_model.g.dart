// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MediaModelAdapter extends TypeAdapter<MediaModel> {
  @override
  final int typeId = 0;

  @override
  MediaModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MediaModel(
      id: fields[0] as String,
      title: fields[1] as String,
      artist: fields[2] as String,
      album: fields[3] as String,
      path: fields[4] as String,
      artPath: fields[5] as String?,
      durationMs: fields[6] as int,
      isVideo: fields[7] as bool,
      playCount: fields[8] as int,
      lastPlayed: fields[9] as DateTime?,
      isFavorite: fields[10] as bool,
      folder: fields[11] as String?,
      size: fields[12] as int? ?? 0,
      dateAdded: fields[13] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, MediaModel obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.artist)
      ..writeByte(3)
      ..write(obj.album)
      ..writeByte(4)
      ..write(obj.path)
      ..writeByte(5)
      ..write(obj.artPath)
      ..writeByte(6)
      ..write(obj.durationMs)
      ..writeByte(7)
      ..write(obj.isVideo)
      ..writeByte(8)
      ..write(obj.playCount)
      ..writeByte(9)
      ..write(obj.lastPlayed)
      ..writeByte(10)
      ..write(obj.isFavorite)
      ..writeByte(11)
      ..write(obj.folder)
      ..writeByte(12)
      ..write(obj.size)
      ..writeByte(13)
      ..write(obj.dateAdded);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
