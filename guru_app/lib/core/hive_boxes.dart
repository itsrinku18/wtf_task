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

Future<Box<dynamic>> openSessionsBox() async {
  if (Hive.isBoxOpen(sessionsBoxName)) {
    return Hive.box<dynamic>(sessionsBoxName);
  }
  return Hive.openBox<dynamic>(sessionsBoxName);
}
