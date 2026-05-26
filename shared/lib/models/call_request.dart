import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'call_request.g.dart';

@HiveType(typeId: 4)
@JsonEnum(alwaysCreate: true)
enum CallRequestStatus {
  @HiveField(0)
  @JsonValue('pending')
  pending,

  @HiveField(1)
  @JsonValue('approved')
  approved,

  @HiveField(2)
  @JsonValue('declined')
  declined,

  @HiveField(3)
  @JsonValue('cancelled')
  cancelled,
}

@HiveType(typeId: 5)
@JsonSerializable(explicitToJson: true)
class CallRequest extends Equatable {
  const CallRequest({
    required this.id,
    required this.memberId,
    required this.trainerId,
    required this.requestedAt,
    required this.scheduledFor,
    required this.note,
    required this.status,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String memberId;

  @HiveField(2)
  final String trainerId;

  @HiveField(3)
  final DateTime requestedAt;

  @HiveField(4)
  final DateTime scheduledFor;

  @HiveField(5)
  final String note;

  @HiveField(6)
  final CallRequestStatus status;

  factory CallRequest.fromJson(Map<String, dynamic> json) =>
      _$CallRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CallRequestToJson(this);

  CallRequest copyWith({
    String? id,
    String? memberId,
    String? trainerId,
    DateTime? requestedAt,
    DateTime? scheduledFor,
    String? note,
    CallRequestStatus? status,
  }) {
    return CallRequest(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      trainerId: trainerId ?? this.trainerId,
      requestedAt: requestedAt ?? this.requestedAt,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      note: note ?? this.note,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props =>
      [id, memberId, trainerId, requestedAt, scheduledFor, note, status];
}
