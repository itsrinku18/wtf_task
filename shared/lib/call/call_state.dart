import 'package:equatable/equatable.dart';

/// Participant tile data for in-call UI.
class CallParticipant extends Equatable {
  const CallParticipant({
    required this.agoraUid,
    required this.name,
    required this.isLocal,
  });

  final int agoraUid;
  final String name;
  final bool isLocal;

  @override
  List<Object?> get props => [agoraUid, name, isLocal];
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
    this.isPreviewReady = false,
    this.errorMessage,
    this.roomId,
    this.userId,
    this.role,
    this.authToken,
    this.agoraUid,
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
  final bool isPreviewReady;
  final String? errorMessage;
  final String? roomId;
  final String? userId;
  final String? role;
  final String? authToken;
  final int? agoraUid;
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
    bool? isPreviewReady,
    String? errorMessage,
    String? roomId,
    String? userId,
    String? role,
    String? authToken,
    int? agoraUid,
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
      isPreviewReady: clearPreview
          ? false
          : (isPreviewReady ?? this.isPreviewReady),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      roomId: roomId ?? this.roomId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      authToken: authToken ?? this.authToken,
      agoraUid: agoraUid ?? this.agoraUid,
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
        isPreviewReady,
        errorMessage,
        roomId,
        userId,
        role,
        authToken,
        agoraUid,
        memberId,
        trainerId,
      ];
}
