import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'room_meta.g.dart';

@HiveType(typeId: 7)
@JsonSerializable(explicitToJson: true)
class RoomMeta extends Equatable {
  const RoomMeta({
    required this.id,
    required this.callRequestId,
    required this.hmsRoomId,
    required this.hmsRoleMember,
    required this.hmsRoleTrainer,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String callRequestId;

  @HiveField(2)
  final String hmsRoomId;

  @HiveField(3)
  final String hmsRoleMember;

  @HiveField(4)
  final String hmsRoleTrainer;

  factory RoomMeta.fromJson(Map<String, dynamic> json) =>
      _$RoomMetaFromJson(json);

  Map<String, dynamic> toJson() => _$RoomMetaToJson(this);

  RoomMeta copyWith({
    String? id,
    String? callRequestId,
    String? hmsRoomId,
    String? hmsRoleMember,
    String? hmsRoleTrainer,
  }) {
    return RoomMeta(
      id: id ?? this.id,
      callRequestId: callRequestId ?? this.callRequestId,
      hmsRoomId: hmsRoomId ?? this.hmsRoomId,
      hmsRoleMember: hmsRoleMember ?? this.hmsRoleMember,
      hmsRoleTrainer: hmsRoleTrainer ?? this.hmsRoleTrainer,
    );
  }

  @override
  List<Object?> get props =>
      [id, callRequestId, hmsRoomId, hmsRoleMember, hmsRoleTrainer];
}
