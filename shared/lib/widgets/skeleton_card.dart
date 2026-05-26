import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_motion.dart';
import '../utils/app_theme.dart';

/// Placeholder card with a left-to-right shimmer sweep.
class SkeletonCard extends StatefulWidget {
  const SkeletonCard({
    super.key,
    this.height = 96,
    this.width,
    this.borderRadius = AppTheme.cardRadius,
    this.margin,
  });

  final double height;
  final double? width;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.normal,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppMotion.tween(controller: _controller),
      builder: (context, child) {
        return Container(
          margin: widget.margin,
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * _controller.value, 0),
              end: Alignment(1 + 2 * _controller.value, 0),
              colors: const [
                AppColors.grey100,
                AppColors.grey200,
                AppColors.grey100,
              ],
              stops: const [0.25, 0.5, 0.75],
            ),
          ),
        );
      },
    );
  }
}
