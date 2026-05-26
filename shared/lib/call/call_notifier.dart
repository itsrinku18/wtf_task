import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/session_log.dart';
import '../services/call_service_impl.dart';
import 'call_state.dart';
import 'token_api.dart';

/// Override in each app `main.dart` with your public Agora App ID.
final agoraAppIdProvider = Provider<String>(
  (ref) => throw UnimplementedError(
    'Provide agoraAppIdProvider.overrideWithValue(kAgoraAppId) in main.dart',
  ),
);

final callServiceImplProvider = Provider<CallServiceImpl>((ref) {
  final appId = ref.watch(agoraAppIdProvider);
  if (appId.isEmpty) {
    throw StateError(
      'AGORA_APP_ID is empty. Set kAgoraAppId or --dart-define=AGORA_APP_ID=...',
    );
  }
  final service = CallServiceImpl(appId: appId);
  ref.onDispose(service.dispose);
  return service;
});

final callNotifierProvider =
    NotifierProvider<CallNotifier, CallState>(CallNotifier.new);

class CallNotifier extends Notifier<CallState> {
  CallServiceImpl get _service => ref.read(callServiceImplProvider);
  Timer? _durationTimer;

  @override
  CallState build() {
    ref.onDispose(() {
      _durationTimer?.cancel();
      _service.onStateChanged = null;
    });
    _service.onStateChanged = (next) {
      state = next;
      _syncDurationTimer(next);
    };
    return _service.state;
  }

  void _syncDurationTimer(CallState next) {
    if (next.isConnected && next.startTime != null) {
      _durationTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        final start = state.startTime;
        if (start == null) return;
        final sec = DateTime.now().difference(start).inSeconds;
        if (sec != state.durationSec) {
          state = state.copyWith(durationSec: sec);
        }
      });
    } else {
      _durationTimer?.cancel();
      _durationTimer = null;
    }
  }

  void configureSession({
    required String memberId,
    required String trainerId,
    String? roomId,
    String? userId,
    String? role,
  }) {
    state = state.copyWith(
      memberId: memberId,
      trainerId: trainerId,
      roomId: roomId ?? state.roomId,
      userId: userId ?? state.userId,
      role: role ?? state.role,
    );
  }

  Future<String> fetchToken({
    required String userId,
    required String roomId,
    required String role,
    String? baseUrl,
  }) async {
    final res = await fetchAgoraToken(
      userId: userId,
      roomId: roomId,
      role: role,
      baseUrl: baseUrl,
    );
    state = state.copyWith(
      authToken: res.token,
      roomId: res.roomId,
      userId: res.userId,
      agoraUid: res.uid,
      role: role,
    );
    return res.token;
  }

  Future<void> startPreview({
    required String roomId,
    required String userId,
    required String role,
    required String token,
  }) async {
    await _service.startPreview(
      roomId: roomId,
      userId: userId,
      role: role,
      token: token,
      agoraUid: state.agoraUid,
    );
  }

  Future<void> joinCall({
    required String roomId,
    required String userId,
    required String role,
    required String token,
  }) async {
    await _service.join(
      roomId: roomId,
      userId: userId,
      role: role,
      token: token,
      agoraUid: state.agoraUid,
    );
  }

  Future<void> leaveCall() => _service.leave();

  Future<void> toggleMute() => _service.toggleMute();

  Future<void> toggleVideo() => _service.toggleVideo();

  Future<void> switchCamera() => _service.switchCamera();

  Future<SessionLog?> saveSession({
    int? rating,
    String? trainerNotes,
    String? memberNotes,
  }) {
    return _service.persistSessionLog(
      memberId: state.memberId,
      trainerId: state.trainerId,
      rating: rating,
      trainerNotes: trainerNotes,
      memberNotes: memberNotes,
    );
  }

  void reset() {
    state = CallState.initial();
  }
}
