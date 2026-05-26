// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_log.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SessionLogAdapter extends TypeAdapter<SessionLog> {
  @override
  final int typeId = 6;

  @override
  SessionLog read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SessionLog(
      id: fields[0] as String,
      memberId: fields[1] as String,
      trainerId: fields[2] as String,
      startedAt: fields[3] as DateTime,
      endedAt: fields[4] as DateTime,
      durationSec: fields[5] as int,
      rating: fields[6] as int?,
      trainerNotes: fields[7] as String?,
      memberNotes: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SessionLog obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.memberId)
      ..writeByte(2)
      ..write(obj.trainerId)
      ..writeByte(3)
      ..write(obj.startedAt)
      ..writeByte(4)
      ..write(obj.endedAt)
      ..writeByte(5)
      ..write(obj.durationSec)
      ..writeByte(6)
      ..write(obj.rating)
      ..writeByte(7)
      ..write(obj.trainerNotes)
      ..writeByte(8)
      ..write(obj.memberNotes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionLogAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionLog _$SessionLogFromJson(Map<String, dynamic> json) => SessionLog(
      id: json['id'] as String,
      memberId: json['memberId'] as String,
      trainerId: json['trainerId'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      endedAt: DateTime.parse(json['endedAt'] as String),
      durationSec: (json['durationSec'] as num).toInt(),
      rating: (json['rating'] as num?)?.toInt(),
      trainerNotes: json['trainerNotes'] as String?,
      memberNotes: json['memberNotes'] as String?,
    );

Map<String, dynamic> _$SessionLogToJson(SessionLog instance) =>
    <String, dynamic>{
      'id': instance.id,
      'memberId': instance.memberId,
      'trainerId': instance.trainerId,
      'startedAt': instance.startedAt.toIso8601String(),
      'endedAt': instance.endedAt.toIso8601String(),
      'durationSec': instance.durationSec,
      'rating': instance.rating,
      'trainerNotes': instance.trainerNotes,
      'memberNotes': instance.memberNotes,
    };
