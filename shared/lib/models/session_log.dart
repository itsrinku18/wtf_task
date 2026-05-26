import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'session_log.g.dart';

@HiveType(typeId: 6)
@JsonSerializable(explicitToJson: true)
class SessionLog extends Equatable {
  const SessionLog({
    required this.id,
    required this.memberId,
    required this.trainerId,
    required this.startedAt,
    required this.endedAt,
    required this.durationSec,
    this.rating,
    this.trainerNotes,
    this.memberNotes,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String memberId;

  @HiveField(2)
  final String trainerId;

  @HiveField(3)
  final DateTime startedAt;

  @HiveField(4)
  final DateTime endedAt;

  @HiveField(5)
  final int durationSec;

  @HiveField(6)
  final int? rating;

  @HiveField(7)
  final String? trainerNotes;

  @HiveField(8)
  final String? memberNotes;

  factory SessionLog.fromJson(Map<String, dynamic> json) =>
      _$SessionLogFromJson(json);

  Map<String, dynamic> toJson() => _$SessionLogToJson(this);

  SessionLog copyWith({
    String? id,
    String? memberId,
    String? trainerId,
    DateTime? startedAt,
    DateTime? endedAt,
    int? durationSec,
    Object? rating = _unset,
    Object? trainerNotes = _unset,
    Object? memberNotes = _unset,
  }) {
    return SessionLog(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      trainerId: trainerId ?? this.trainerId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      durationSec: durationSec ?? this.durationSec,
      rating: identical(rating, _unset) ? this.rating : rating as int?,
      trainerNotes: identical(trainerNotes, _unset)
          ? this.trainerNotes
          : trainerNotes as String?,
      memberNotes: identical(memberNotes, _unset)
          ? this.memberNotes
          : memberNotes as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        memberId,
        trainerId,
        startedAt,
        endedAt,
        durationSec,
        rating,
        trainerNotes,
        memberNotes,
      ];
}

const _unset = Object();
