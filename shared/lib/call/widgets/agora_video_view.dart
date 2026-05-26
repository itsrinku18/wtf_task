import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../call_notifier.dart';

/// Renders local or remote Agora video for a given [uid].
class AgoraRtcVideoView extends ConsumerWidget {
  const AgoraRtcVideoView({
    super.key,
    required this.uid,
    this.channelId,
    this.isLocalPreview = false,
    this.isLocal = false,
    this.mirror = false,
  });

  /// Agora user id (`0` for local camera preview).
  final int uid;

  /// Agora channel name (required for remote tiles).
  final String? channelId;

  final bool isLocalPreview;
  final bool isLocal;
  final bool mirror;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(callServiceImplProvider).engine;
    final roomId = channelId ?? ref.watch(callNotifierProvider).roomId ?? '';

    if (engine == null) {
      return const ColoredBox(color: Colors.black);
    }

    final useLocalController = isLocalPreview || isLocal;
    final canvasUid = isLocalPreview ? 0 : (isLocal ? 0 : uid);

    final controller = useLocalController
        ? VideoViewController(
            rtcEngine: engine,
            canvas: VideoCanvas(uid: canvasUid),
            useAndroidSurfaceView: true,
            useFlutterTexture: true,
          )
        : VideoViewController.remote(
            rtcEngine: engine,
            canvas: VideoCanvas(uid: uid),
            connection: RtcConnection(channelId: roomId),
            useAndroidSurfaceView: true,
            useFlutterTexture: true,
          );

    return AgoraVideoView(controller: controller);
  }
}
