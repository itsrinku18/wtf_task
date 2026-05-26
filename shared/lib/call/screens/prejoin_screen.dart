import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hmssdk_flutter/hmssdk_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/app_theme.dart';
import '../call_notifier.dart';
import '../call_route_args.dart';

class PreJoinScreen extends ConsumerStatefulWidget {
  const PreJoinScreen({super.key, required this.args});

  final CallRouteArgs args;

  @override
  ConsumerState<PreJoinScreen> createState() => _PreJoinScreenState();
}

class _PreJoinScreenState extends ConsumerState<PreJoinScreen> {
  bool _loading = true;
  String? _error;
  bool _joining = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final notifier = ref.read(callNotifierProvider.notifier);
    notifier.configureSession(
      memberId: widget.args.memberId,
      trainerId: widget.args.trainerId,
      roomId: widget.args.roomId,
      userId: widget.args.userId,
      role: widget.args.role,
    );

    final cam = await Permission.camera.request();
    final mic = await Permission.microphone.request();
    if (!cam.isGranted || !mic.isGranted) {
      setState(() {
        _loading = false;
        _error = 'Camera and microphone permissions are required.';
      });
      return;
    }

    try {
      final token = await notifier.fetchToken(
        userId: widget.args.userId,
        roomId: widget.args.roomId,
        role: widget.args.role,
      );
      await notifier.startPreview(
        roomId: widget.args.roomId,
        userId: widget.args.userId,
        role: widget.args.role,
        token: token,
      );
      setState(() {
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _join() async {
    setState(() => _joining = true);
    final notifier = ref.read(callNotifierProvider.notifier);
    final state = ref.read(callNotifierProvider);
    final token = state.authToken;
    if (token == null) {
      setState(() {
        _joining = false;
        _error = 'Missing auth token';
      });
      return;
    }

    try {
      await notifier.joinCall(
        roomId: widget.args.roomId,
        userId: widget.args.userId,
        role: widget.args.role,
        token: token,
      );
      if (mounted) context.go('/call', extra: widget.args);
    } catch (e) {
      setState(() {
        _joining = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final call = ref.watch(callNotifierProvider);
    final primary = widget.args.primaryColor;
    final roleLabel = widget.args.isTrainerApp
        ? 'Joining as Trainer'
        : 'Joining as Member';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-join'),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Ready to join? Check mic and camera.',
                    style: AppTextStyles.h2,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      roleLabel,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ColoredBox(
                        color: AppColors.grey900,
                        child: call.previewTrack != null
                            ? HMSVideoView(
                                track: call.previewTrack!,
                                setMirror: true,
                                scaleType: ScaleType.SCALE_ASPECT_FILL,
                              )
                            : const Center(
                                child: Icon(
                                  Icons.videocam_off_rounded,
                                  color: Colors.white54,
                                  size: 48,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _ToggleButton(
                        icon: call.isMuted
                            ? Icons.mic_off_rounded
                            : Icons.mic_rounded,
                        label: call.isMuted ? 'Mic off' : 'Mic on',
                        selected: !call.isMuted,
                        color: primary,
                        onTap: () =>
                            ref.read(callNotifierProvider.notifier).toggleMute(),
                      ),
                      const SizedBox(width: 16),
                      _ToggleButton(
                        icon: call.isVideoOff
                            ? Icons.videocam_off_rounded
                            : Icons.videocam_rounded,
                        label: call.isVideoOff ? 'Camera off' : 'Camera on',
                        selected: !call.isVideoOff,
                        color: primary,
                        onTap: () => ref
                            .read(callNotifierProvider.notifier)
                            .toggleVideo(),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    height: AppTheme.buttonHeight,
                    child: ElevatedButton(
                      onPressed: _joining ? null : _join,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                      ),
                      child: _joining
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Join call'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? color : AppColors.grey300,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? color : AppColors.grey500),
            const SizedBox(height: 4),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
