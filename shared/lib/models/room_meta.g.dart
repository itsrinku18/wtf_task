// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_meta.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RoomMetaAdapter extends TypeAdapter<RoomMeta> {
  @override
  final int typeId = 7;

  @override
  RoomMeta read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RoomMeta(
      id: fields[0] as String,
      callRequestId: fields[1] as String,
      hmsRoomId: fields[2] as String,
      hmsRoleMember: fields[3] as String,
      hmsRoleTrainer: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, RoomMeta obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.callRequestId)
      ..writeByte(2)
      ..write(obj.hmsRoomId)
      ..writeByte(3)
      ..write(obj.hmsRoleMember)
      ..writeByte(4)
      ..write(obj.hmsRoleTrainer);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoomMetaAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomMeta _$RoomMetaFromJson(Map<String, dynamic> json) => RoomMeta(
      id: json['id'] as String,
      callRequestId: json['callRequestId'] as String,
      hmsRoomId: json['hmsRoomId'] as String,
      hmsRoleMember: json['hmsRoleMember'] as String,
      hmsRoleTrainer: json['hmsRoleTrainer'] as String,
    );

Map<String, dynamic> _$RoomMetaToJson(RoomMeta instance) => <String, dynamic>{
      'id': instance.id,
      'callRequestId': instance.callRequestId,
      'hmsRoomId': instance.hmsRoomId,
      'hmsRoleMember': instance.hmsRoleMember,
      'hmsRoleTrainer': instance.hmsRoleTrainer,
    };
