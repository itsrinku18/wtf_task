import 'package:shared/shared.dart';

import 'constants.dart';

CallRouteArgs guruCallArgs({
  String roomId = 'demo-room',
  String userId = 'member-dk',
  String role = 'member',
  String memberId = 'member-dk',
  String trainerId = 't1',
}) {
  return CallRouteArgs(
    primaryColor: kGuruPrimary,
    isTrainerApp: false,
    roomId: roomId,
    userId: userId,
    role: role,
    memberId: memberId,
    trainerId: trainerId,
    homeRoute: '/home',
  );
}
