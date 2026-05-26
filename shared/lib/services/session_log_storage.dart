import 'package:hive_flutter/hive_flutter.dart';

import '../models/session_log.dart';

const String sessionsBoxName = 'sessions';

Future<Box<dynamic>> openSessionsBox() async {
  if (Hive.isBoxOpen(sessionsBoxName)) {
    return Hive.box<dynamic>(sessionsBoxName);
  }
  return Hive.openBox<dynamic>(sessionsBoxName);
}

Future<void> saveSessionLog(SessionLog log) async {
  final box = await openSessionsBox();
  await box.put(log.id, log);
}

Future<List<SessionLog>> loadSessionLogs() async {
  final box = await openSessionsBox();
  return box.values.whereType<SessionLog>().toList();
}
