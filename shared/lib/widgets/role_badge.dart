import 'package:flutter/material.dart';

import '../models/user.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';

/// AppBar-style chip showing role and display name, e.g. `Trainer • Aarav`.
class RoleBadge extends StatelessWidget {
  const RoleBadge({
    super.key,
    required this.role,
    required this.name,
    this.compact = false,
  });

  factory RoleBadge.fromUser(User user, {bool compact = false}) {
    return RoleBadge(
      role: user.role,
      name: user.name,
      compact: compact,
    );
  }

  final UserRole role;
  final String name;
  final bool compact;

  String get _roleLabel => switch (role) {
        UserRole.trainer => 'Trainer',
        UserRole.member => 'Member',
      };

  Color get _accent => switch (role) {
        UserRole.trainer => AppColors.trainerPrimary,
        UserRole.member => AppColors.guruPrimary,
      };

  @override
  Widget build(BuildContext context) {
    final label = '$_roleLabel • $name';
    final textStyle = (compact ? AppTextStyles.caption : AppTextStyles.bodySmall)
        .copyWith(
      color: AppColors.onPrimaryContainer(_accent),
      fontWeight: FontWeight.w600,
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer(_accent),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: textStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Wraps [RoleBadge] for use in an [AppBar] `title` or `actions` slot.
class RoleBadgeAppBarTitle extends StatelessWidget implements PreferredSizeWidget {
  const RoleBadgeAppBarTitle({
    super.key,
    required this.role,
    required this.name,
    this.leading,
  });

  final UserRole role;
  final String name;
  final Widget? leading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: RoleBadge(role: role, name: name),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
