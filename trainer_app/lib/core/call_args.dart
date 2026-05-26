import 'package:shared/shared.dart';

import 'constants.dart';

CallRouteArgs trainerCallArgs({
  String roomId = 'demo-room',
  String userId = 't1',
  String role = 'host',
  String memberId = 'member-dk',
  String trainerId = 't1',
}) {
  return CallRouteArgs(
    primaryColor: kTrainerPrimary,
    isTrainerApp: true,
    roomId: roomId,
    userId: userId,
    role: role,
    memberId: memberId,
    trainerId: trainerId,
    homeRoute: '/home',
  );
}
