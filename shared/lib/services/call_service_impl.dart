import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:uuid/uuid.dart';

import '../call/agora_uid.dart';
import '../call/call_state.dart';
import '../models/session_log.dart';
import 'session_log_storage.dart';

typedef CallStateCallback = void Function(CallState state);

/// Agora RTC wrapper for Guru and Trainer apps.
class CallServiceImpl {
  CallServiceImpl({required String appId}) : _appId = appId;

  final String _appId;
  final _uuid = const Uuid();

  RtcEngine? _engine;
  bool _engineReady = false;
  bool _inChannel = false;
  bool _previewActive = false;
  final Set<int> _remoteUids = {};

  CallState _state = CallState.initial();
  CallStateCallback? onStateChanged;

  DateTime? _startTime;
  DateTime? _endTime;

  RtcEngine? get engine => _engine;
  CallState get state => _state;

  void _emit(CallState next) {
    _state = next;
    onStateChanged?.call(_state);
  }

  Future<RtcEngine> _ensureEngine() async {
    if (_engine != null && _engineReady) {
      return _engine!;
    }

    final engine = createAgoraRtcEngine();
    await engine.initialize(
      RtcEngineContext(
        appId: _appId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ),
    );

    engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          _inChannel = true;
          _startTime = DateTime.now();
          _endTime = null;
          _syncParticipants();
          _emit(
            _state.copyWith(
              isConnected: true,
              isReconnecting: false,
              startTime: _startTime,
              durationSec: 0,
            ),
          );
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          _remoteUids.add(remoteUid);
          _syncParticipants();
        },
        onUserOffline: (connection, remoteUid, reason) {
          _remoteUids.remove(remoteUid);
          _syncParticipants();
        },
        onLeaveChannel: (connection, stats) {
          _inChannel = false;
          _remoteUids.clear();
          _emit(
            _state.copyWith(
              isConnected: false,
              isReconnecting: false,
              participants: const [],
            ),
          );
        },
        onError: (err, msg) {
          _emit(_state.copyWith(errorMessage: msg));
        },
        onConnectionStateChanged: (connection, state, reason) {
          if (state == ConnectionStateType.connectionStateReconnecting) {
            _emit(_state.copyWith(isReconnecting: true));
          } else if (state == ConnectionStateType.connectionStateConnected) {
            _emit(_state.copyWith(isReconnecting: false));
          }
        },
      ),
    );

    await engine.enableVideo();
    await engine.enableAudio();

    _engine = engine;
    _engineReady = true;
    return engine;
  }

  void _syncParticipants() {
    final localUid = _state.agoraUid;
    if (localUid == null) return;

    final list = <CallParticipant>[
      CallParticipant(
        agoraUid: localUid,
        name: _state.userId ?? 'You',
        isLocal: true,
      ),
      ..._remoteUids.map(
        (uid) => CallParticipant(
          agoraUid: uid,
          name: 'Participant $uid',
          isLocal: false,
        ),
      ),
    ];
    _emit(_state.copyWith(participants: list));
  }

  Future<void> startPreview({
    required String roomId,
    required String userId,
    required String role,
    required String token,
    int? agoraUid,
  }) async {
    final engine = await _ensureEngine();
    final uid = agoraUid ?? agoraUidFromUserId(userId);

    _emit(
      _state.copyWith(
        roomId: roomId,
        userId: userId,
        role: role,
        authToken: token,
        agoraUid: uid,
        clearError: true,
      ),
    );

    await engine.muteLocalAudioStream(_state.isMuted);
    await engine.muteLocalVideoStream(_state.isVideoOff);

    if (!_previewActive) {
      await engine.startPreview();
      _previewActive = true;
    }

    _emit(_state.copyWith(isPreviewReady: true));
  }

  Future<void> join({
    required String roomId,
    required String userId,
    required String role,
    required String token,
    int? agoraUid,
  }) async {
    final engine = await _ensureEngine();
    final uid = agoraUid ?? _state.agoraUid ?? agoraUidFromUserId(userId);

    _emit(
      _state.copyWith(
        roomId: roomId,
        userId: userId,
        role: role,
        authToken: token,
        agoraUid: uid,
        clearError: true,
      ),
    );

    if (_inChannel) return;

    await engine.joinChannel(
      token: token,
      channelId: roomId,
      uid: uid,
      options: const ChannelMediaOptions(
        channelProfile: ChannelProfileType.channelProfileCommunication,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        publishCameraTrack: true,
        publishMicrophoneTrack: true,
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
      ),
    );
  }

  Future<void> leave() async {
    _endTime ??= DateTime.now();
    final engine = _engine;
    if (engine != null) {
      if (_inChannel) {
        await engine.leaveChannel();
      }
      if (_previewActive) {
        await engine.stopPreview();
        _previewActive = false;
      }
    }
    _inChannel = false;
    _remoteUids.clear();
    _emit(
      _state.copyWith(
        isConnected: false,
        isReconnecting: false,
        participants: const [],
        clearPreview: true,
      ),
    );
  }

  Future<void> toggleMute() async {
    final next = !_state.isMuted;
    await _engine?.muteLocalAudioStream(next);
    _emit(_state.copyWith(isMuted: next));
  }

  Future<void> toggleVideo() async {
    final next = !_state.isVideoOff;
    await _engine?.muteLocalVideoStream(next);
    _emit(_state.copyWith(isVideoOff: next));
  }

  Future<void> switchCamera() async {
    await _engine?.switchCamera();
  }

  Future<SessionLog?> persistSessionLog({
    required String memberId,
    required String trainerId,
    int? rating,
    String? trainerNotes,
    String? memberNotes,
  }) async {
    final end = _endTime ?? DateTime.now();
    final start = _startTime;
    if (start == null) return null;

    final log = SessionLog(
      id: _uuid.v4(),
      memberId: memberId,
      trainerId: trainerId,
      startedAt: start,
      endedAt: end,
      durationSec: end.difference(start).inSeconds,
      rating: rating,
      trainerNotes: trainerNotes,
      memberNotes: memberNotes,
    );
    await saveSessionLog(log);
    _startTime = null;
    _endTime = null;
    return log;
  }

  Future<void> dispose() async {
    final engine = _engine;
    if (engine != null) {
      if (_inChannel) {
        await engine.leaveChannel();
      }
      if (_previewActive) {
        await engine.stopPreview();
      }
      await engine.release();
    }
    _engine = null;
    _engineReady = false;
    _inChannel = false;
    _previewActive = false;
    _remoteUids.clear();
  }
}
