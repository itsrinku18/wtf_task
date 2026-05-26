import 'package:equatable/equatable.dart';
import 'package:hmssdk_flutter/hmssdk_flutter.dart';

/// Participant tile data for in-call UI.
class CallParticipant extends Equatable {
  const CallParticipant({
    required this.peerId,
    required this.name,
    required this.isLocal,
    this.videoTrack,
  });

  final String peerId;
  final String name;
  final bool isLocal;
  final HMSVideoTrack? videoTrack;

  CallParticipant copyWith({
    String? name,
    HMSVideoTrack? videoTrack,
    bool clearVideo = false,
  }) {
    return CallParticipant(
      peerId: peerId,
      name: name ?? this.name,
      isLocal: isLocal,
      videoTrack: clearVideo ? null : (videoTrack ?? this.videoTrack),
    );
  }

  @override
  List<Object?> get props => [peerId, name, isLocal, videoTrack];
}

/// Live call state driven by [CallNotifier] and [CallServiceImpl].
class CallState extends Equatable {
  const CallState({
    this.isConnected = false,
    this.isMuted = false,
    this.isVideoOff = false,
    this.participants = const [],
    this.startTime,
    this.durationSec = 0,
    this.isReconnecting = false,
    this.previewTrack,
    this.errorMessage,
    this.roomId,
    this.userId,
    this.role,
    this.authToken,
    this.memberId = 'member-dk',
    this.trainerId = 't1',
  });

  final bool isConnected;
  final bool isMuted;
  final bool isVideoOff;
  final List<CallParticipant> participants;
  final DateTime? startTime;
  final int durationSec;
  final bool isReconnecting;
  final HMSVideoTrack? previewTrack;
  final String? errorMessage;
  final String? roomId;
  final String? userId;
  final String? role;
  final String? authToken;
  final String memberId;
  final String trainerId;

  factory CallState.initial() => const CallState();

  CallState copyWith({
    bool? isConnected,
    bool? isMuted,
    bool? isVideoOff,
    List<CallParticipant>? participants,
    DateTime? startTime,
    int? durationSec,
    bool? isReconnecting,
    HMSVideoTrack? previewTrack,
    String? errorMessage,
    String? roomId,
    String? userId,
    String? role,
    String? authToken,
    String? memberId,
    String? trainerId,
    bool clearPreview = false,
    bool clearError = false,
  }) {
    return CallState(
      isConnected: isConnected ?? this.isConnected,
      isMuted: isMuted ?? this.isMuted,
      isVideoOff: isVideoOff ?? this.isVideoOff,
      participants: participants ?? this.participants,
      startTime: startTime ?? this.startTime,
      durationSec: durationSec ?? this.durationSec,
      isReconnecting: isReconnecting ?? this.isReconnecting,
      previewTrack: clearPreview ? null : (previewTrack ?? this.previewTrack),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      roomId: roomId ?? this.roomId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      authToken: authToken ?? this.authToken,
      memberId: memberId ?? this.memberId,
      trainerId: trainerId ?? this.trainerId,
    );
  }

  @override
  List<Object?> get props => [
        isConnected,
        isMuted,
        isVideoOff,
        participants,
        startTime,
        durationSec,
        isReconnecting,
        previewTrack,
        errorMessage,
        roomId,
        userId,
        role,
        authToken,
        memberId,
        trainerId,
      ];
}
