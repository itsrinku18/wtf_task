// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_request.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CallRequestAdapter extends TypeAdapter<CallRequest> {
  @override
  final int typeId = 5;

  @override
  CallRequest read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CallRequest(
      id: fields[0] as String,
      memberId: fields[1] as String,
      trainerId: fields[2] as String,
      requestedAt: fields[3] as DateTime,
      scheduledFor: fields[4] as DateTime,
      note: fields[5] as String,
      status: fields[6] as CallRequestStatus,
    );
  }

  @override
  void write(BinaryWriter writer, CallRequest obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.memberId)
      ..writeByte(2)
      ..write(obj.trainerId)
      ..writeByte(3)
      ..write(obj.requestedAt)
      ..writeByte(4)
      ..write(obj.scheduledFor)
      ..writeByte(5)
      ..write(obj.note)
      ..writeByte(6)
      ..write(obj.status);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CallRequestAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CallRequestStatusAdapter extends TypeAdapter<CallRequestStatus> {
  @override
  final int typeId = 4;

  @override
  CallRequestStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return CallRequestStatus.pending;
      case 1:
        return CallRequestStatus.approved;
      case 2:
        return CallRequestStatus.declined;
      case 3:
        return CallRequestStatus.cancelled;
      default:
        return CallRequestStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, CallRequestStatus obj) {
    switch (obj) {
      case CallRequestStatus.pending:
        writer.writeByte(0);
        break;
      case CallRequestStatus.approved:
        writer.writeByte(1);
        break;
      case CallRequestStatus.declined:
        writer.writeByte(2);
        break;
      case CallRequestStatus.cancelled:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CallRequestStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CallRequest _$CallRequestFromJson(Map<String, dynamic> json) => CallRequest(
      id: json['id'] as String,
      memberId: json['memberId'] as String,
      trainerId: json['trainerId'] as String,
      requestedAt: DateTime.parse(json['requestedAt'] as String),
      scheduledFor: DateTime.parse(json['scheduledFor'] as String),
      note: json['note'] as String,
      status: $enumDecode(_$CallRequestStatusEnumMap, json['status']),
    );

Map<String, dynamic> _$CallRequestToJson(CallRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'memberId': instance.memberId,
      'trainerId': instance.trainerId,
      'requestedAt': instance.requestedAt.toIso8601String(),
      'scheduledFor': instance.scheduledFor.toIso8601String(),
      'note': instance.note,
      'status': _$CallRequestStatusEnumMap[instance.status]!,
    };

const _$CallRequestStatusEnumMap = {
  CallRequestStatus.pending: 'pending',
  CallRequestStatus.approved: 'approved',
  CallRequestStatus.declined: 'declined',
  CallRequestStatus.cancelled: 'cancelled',
};
