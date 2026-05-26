import 'package:hive_flutter/hive_flutter.dart';

import 'constants.dart';

Future<Box<dynamic>> openAuthBox() async {
  if (Hive.isBoxOpen(authBoxName)) {
    return Hive.box<dynamic>(authBoxName);
  }
  return Hive.openBox<dynamic>(authBoxName);
}

Future<Box<dynamic>> openScheduleBox() async {
  if (Hive.isBoxOpen(scheduleBoxName)) {
    return Hive.box<dynamic>(scheduleBoxName);
  }
  return Hive.openBox<dynamic>(scheduleBoxName);
}

Future<Box<dynamic>> openRoomBox() async {
  if (Hive.isBoxOpen(roomBoxName)) {
    return Hive.box<dynamic>(roomBoxName);
  }
  return Hive.openBox<dynamic>(roomBoxName);
}

Future<Box<dynamic>> openChatBox() async {
  if (Hive.isBoxOpen(chatBoxName)) {
    return Hive.box<dynamic>(chatBoxName);
  }
  return Hive.openBox<dynamic>(chatBoxName);
}
