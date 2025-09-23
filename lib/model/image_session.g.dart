// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_session.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ImageSessionAdapter extends TypeAdapter<ImageSession> {
  @override
  final int typeId = 3;

  @override
  ImageSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ImageSession(
      id: fields[0] as String,
      title: fields[1] as String,
      prompt: fields[2] as String,
      imageUrl: fields[3] as String,
      createdAt: fields[4] as DateTime,
      updatedAt: fields[5] as DateTime,
      lastVisitedAt: fields[6] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, ImageSession obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.prompt)
      ..writeByte(3)
      ..write(obj.imageUrl)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt)
      ..writeByte(6)
      ..write(obj.lastVisitedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ImageSessionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
