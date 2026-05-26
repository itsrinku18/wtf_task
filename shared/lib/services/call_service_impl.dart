import 'dart:async';

import 'package:hmssdk_flutter/hmssdk_flutter.dart';
import 'package:uuid/uuid.dart';

import '../call/call_state.dart';
import '../models/session_log.dart';
import 'session_log_storage.dart';

typedef CallStateCallback = void Function(CallState state);

/// 100ms RTC wrapper implementing [HMSUpdateListener].
class CallServiceImpl implements HMSUpdateListener, HMSPreviewListener {
  CallServiceImpl();

  final HMSSDK _hmsSdk = HMSSDK();
  final _uuid = const Uuid();
  bool _sdkBuilt = false;

  CallState _state = CallState.initial();
  CallStateCallback? onStateChanged;

  DateTime? _startTime;
  DateTime? _endTime;
  CallState get state => _state;

  void _emit(CallState next) {
    _state = next;
    onStateChanged?.call(_state);
  }

  Future<void> _ensureSdk() async {
    if (!_sdkBuilt) {
      await _hmsSdk.build();
      _hmsSdk.addUpdateListener(listener: this);
      _hmsSdk.addPreviewListener(listener: this);
      _sdkBuilt = true;
    }
  }

  Future<void> startPreview({
    required String roomId,
    required String userId,
    required String role,
    required String token,
  }) async {
    await _ensureSdk();
    _emit(
      _state.copyWith(
        roomId: roomId,
        userId: userId,
        role: role,
        authToken: token,
        clearError: true,
      ),
    );
    await _hmsSdk.preview(
      config: HMSConfig(authToken: token, userName: userId),
    );
  }

  Future<void> join({
    required String roomId,
    required String userId,
    required String role,
    required String token,
  }) async {
    await _ensureSdk();
    _emit(
      _state.copyWith(
        roomId: roomId,
        userId: userId,
        role: role,
        authToken: token,
        clearError: true,
      ),
    );
    await _hmsSdk.join(
      config: HMSConfig(authToken: token, userName: userId),
    );
  }

  Future<void> leave() async {
    _endTime ??= DateTime.now();
    await _hmsSdk.leave();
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
    await _hmsSdk.toggleMicMuteState();
    final local = await _hmsSdk.getLocalPeer();
    if (local != null) {
      final muted = await _hmsSdk.isAudioMute(peer: local);
      _emit(_state.copyWith(isMuted: muted));
    } else {
      _emit(_state.copyWith(isMuted: !_state.isMuted));
    }
  }

  Future<void> toggleVideo() async {
    await _hmsSdk.toggleCameraMuteState();
    final local = await _hmsSdk.getLocalPeer();
    if (local != null) {
      final muted = await _hmsSdk.isVideoMute(peer: local);
      _emit(_state.copyWith(isVideoOff: muted));
    } else {
      _emit(_state.copyWith(isVideoOff: !_state.isVideoOff));
    }
  }

  Future<void> switchCamera() async {
    await _hmsSdk.switchCamera();
  }

  /// Persists [SessionLog] after the room has been left.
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

  List<CallParticipant> _participantsFromPeers(List<HMSPeer> peers) {
    return peers.map((peer) {
      HMSVideoTrack? video;
      if (peer.videoTrack is HMSVideoTrack) {
        video = peer.videoTrack as HMSVideoTrack;
      }
      return CallParticipant(
        peerId: peer.peerId,
        name: peer.name,
        isLocal: peer.isLocal,
        videoTrack: video,
      );
    }).toList();
  }

  void _refreshPeers() async {
    final peers = await _hmsSdk.getPeers();
    if (peers == null) return;
    _emit(_state.copyWith(participants: _participantsFromPeers(peers)));
  }

  // ——— HMSPreviewListener ———

  @override
  void onPreview({required HMSRoom room, required List<HMSTrack> localTracks}) {
    HMSVideoTrack? preview;
    for (final t in localTracks) {
      if (t is HMSVideoTrack) {
        preview = t;
        break;
      }
    }
    _emit(_state.copyWith(previewTrack: preview));
  }

  @override
  void onHMSError({required HMSException error}) {
    _emit(_state.copyWith(errorMessage: error.message));
  }

  @override
  void onPeerUpdate({required HMSPeer peer, required HMSPeerUpdate update}) {
    _refreshPeers();
  }

  @override
  void onRoomUpdate({required HMSRoom room, required HMSRoomUpdate update}) {}

  @override
  void onAudioDeviceChanged({
    HMSAudioDevice? currentAudioDevice,
    List<HMSAudioDevice>? availableAudioDevice,
  }) {}

  // ——— HMSUpdateListener ———

  @override
  void onJoin({required HMSRoom room}) {
    _startTime = DateTime.now();
    _endTime = null;
    _refreshPeers();
    _emit(
      _state.copyWith(
        isConnected: true,
        isReconnecting: false,
        startTime: _startTime,
        durationSec: 0,
      ),
    );
  }

  @override
  void onTrackUpdate({
    required HMSTrack track,
    required HMSTrackUpdate trackUpdate,
    required HMSPeer peer,
  }) {
    _refreshPeers();
  }

  @override
  void onMessage({required HMSMessage message}) {}

  @override
  void onUpdateSpeakers({required List<HMSSpeaker> updateSpeakers}) {}

  @override
  void onReconnecting() {
    _emit(_state.copyWith(isReconnecting: true));
  }

  @override
  void onReconnected() {
    _emit(_state.copyWith(isReconnecting: false));
    _refreshPeers();
  }

  @override
  void onRoleChangeRequest({required HMSRoleChangeRequest roleChangeRequest}) {}

  @override
  void onChangeTrackStateRequest({
    required HMSTrackChangeRequest hmsTrackChangeRequest,
  }) {}

  @override
  void onRemovedFromRoom({required HMSPeerRemovedFromPeer hmsPeerRemovedFromPeer}) {
    leave();
  }

  @override
  void onSessionStoreAvailable({HMSSessionStore? hmsSessionStore}) {}

  @override
  void onPeerListUpdate({
    required List<HMSPeer> addedPeers,
    required List<HMSPeer> removedPeers,
  }) {
    _refreshPeers();
  }

  void dispose() {
    _hmsSdk.removeUpdateListener(listener: this);
    _hmsSdk.removePreviewListener(listener: this);
  }
}
