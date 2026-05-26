import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../call_notifier.dart';
import '../call_route_args.dart';
import '../widgets/agora_video_view.dart';

class InCallScreen extends ConsumerWidget {
  const InCallScreen({super.key, required this.args});

  final CallRouteArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final call = ref.watch(callNotifierProvider);
    final notifier = ref.read(callNotifierProvider.notifier);
    final participants = call.participants;
    final channelId = call.roomId;

    return Scaffold(
      backgroundColor: AppColors.grey900,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(
                    _formatDuration(call.durationSec),
                    style: AppTextStyles.caption.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: participants.length <= 1 ? 1 : 2,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: participants.length <= 1 ? 0.75 : 0.85,
                      ),
                      itemCount: participants.isEmpty ? 1 : participants.length,
                      itemBuilder: (context, index) {
                        if (participants.isEmpty) {
                          return const _VideoTile(
                            name: 'Connecting…',
                            agoraUid: null,
                            isLocal: false,
                          );
                        }
                        final p = participants[index];
                        return _VideoTile(
                          name: p.name,
                          agoraUid: p.agoraUid,
                          isLocal: p.isLocal,
                          channelId: channelId,
                        );
                      },
                    ),
                  ),
                  _CallControlBar(
                    primaryColor: args.primaryColor,
                    isTrainerApp: args.isTrainerApp,
                    isMuted: call.isMuted,
                    isVideoOff: call.isVideoOff,
                    onMute: notifier.toggleMute,
                    onVideo: notifier.toggleVideo,
                    onFlip: notifier.switchCamera,
                    onEnd: () async {
                      await notifier.leaveCall();
                      if (context.mounted) {
                        context.go('/postcall', extra: args);
                      }
                    },
                  ),
                ],
              ),
            ),
            if (call.isReconnecting)
              Container(
                color: Colors.black54,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: Colors.white),
                      const SizedBox(height: 12),
                      Text(
                        'Reconnecting...',
                        style: AppTextStyles.body.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({
    required this.name,
    required this.agoraUid,
    required this.isLocal,
    this.channelId,
  });

  final String name;
  final int? agoraUid;
  final bool isLocal;
  final String? channelId;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            color: AppColors.grey800,
            child: agoraUid != null
                ? AgoraRtcVideoView(
                    uid: agoraUid!,
                    channelId: channelId,
                    isLocal: isLocal,
                    mirror: isLocal,
                  )
                : const Center(
                    child: Icon(
                      Icons.person_rounded,
                      color: Colors.white38,
                      size: 56,
                    ),
                  ),
          ),
          Positioned(
            left: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                name,
                style: AppTextStyles.caption.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CallControlBar extends StatelessWidget {
  const _CallControlBar({
    required this.primaryColor,
    required this.isTrainerApp,
    required this.isMuted,
    required this.isVideoOff,
    required this.onMute,
    required this.onVideo,
    required this.onFlip,
    required this.onEnd,
  });

  final Color primaryColor;
  final bool isTrainerApp;
  final bool isMuted;
  final bool isVideoOff;
  final VoidCallback onMute;
  final VoidCallback onVideo;
  final VoidCallback onFlip;
  final Future<void> Function() onEnd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ControlIcon(
            icon: isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
            onTap: onMute,
          ),
          _ControlIcon(
            icon: isVideoOff ? Icons.videocam_off_rounded : Icons.videocam_rounded,
            onTap: onVideo,
          ),
          _ControlIcon(
            icon: Icons.cameraswitch_rounded,
            onTap: onFlip,
          ),
          _ControlIcon(
            icon: Icons.call_end_rounded,
            color: AppColors.error,
            label: isTrainerApp ? 'End for all' : 'Leave',
            onTap: onEnd,
          ),
        ],
      ),
    );
  }
}

class _ControlIcon extends StatelessWidget {
  const _ControlIcon({
    required this.icon,
    required this.onTap,
    this.color,
    this.label,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: color ?? Colors.white24,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Icon(icon, color: Colors.white),
            ),
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: 4),
          Text(
            label!,
            style: AppTextStyles.caption.copyWith(color: Colors.white70),
          ),
        ],
      ],
    );
  }
}
