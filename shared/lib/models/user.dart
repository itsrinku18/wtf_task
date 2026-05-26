import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@HiveType(typeId: 0)
@JsonEnum(alwaysCreate: true)
enum UserRole {
  @HiveField(0)
  @JsonValue('trainer')
  trainer,

  @HiveField(1)
  @JsonValue('member')
  member,
}

@HiveType(typeId: 1)
@JsonSerializable(explicitToJson: true)
class User extends Equatable {
  const User({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.assignedTrainerId,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final UserRole role;

  @HiveField(2)
  final String name;

  @HiveField(3)
  final String email;

  @HiveField(4)
  final String? avatarUrl;

  @HiveField(5)
  final String? assignedTrainerId;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    String? id,
    UserRole? role,
    String? name,
    String? email,
    Object? avatarUrl = _unset,
    Object? assignedTrainerId = _unset,
  }) {
    return User(
      id: id ?? this.id,
      role: role ?? this.role,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl:
          identical(avatarUrl, _unset) ? this.avatarUrl : avatarUrl as String?,
      assignedTrainerId: identical(assignedTrainerId, _unset)
          ? this.assignedTrainerId
          : assignedTrainerId as String?,
    );
  }

  @override
  List<Object?> get props =>
      [id, role, name, email, avatarUrl, assignedTrainerId];
}

const _unset = Object();
