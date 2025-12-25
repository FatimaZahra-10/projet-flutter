// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_xp_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserXpModelAdapter extends TypeAdapter<UserXpModel> {
  @override
  final int typeId = 10;

  @override
  UserXpModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserXpModel(
      totalXp: fields[0] as int,
    );
  }

  @override
  void write(BinaryWriter writer, UserXpModel obj) {
    writer
      ..writeByte(1)
      ..writeByte(0)
      ..write(obj.totalXp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserXpModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
