import 'package:flutter/material.dart';

/// Navigation args for the call flow screens.
class CallRouteArgs {
  const CallRouteArgs({
    required this.primaryColor,
    required this.isTrainerApp,
    required this.roomId,
    required this.userId,
    required this.role,
    required this.memberId,
    required this.trainerId,
    this.homeRoute = '/home',
  });

  final Color primaryColor;
  final bool isTrainerApp;
  final String roomId;
  final String userId;
  final String role;
  final String memberId;
  final String trainerId;
  final String homeRoute;
}
