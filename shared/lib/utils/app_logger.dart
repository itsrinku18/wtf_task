import 'dart:collection';

/// Log domain tags used across apps.
enum AppLogTag {
  chat('[CHAT]'),
  rtc('[RTC]'),
  schedule('[SCHEDULE]'),
  auth('[AUTH]');

  const AppLogTag(this.label);
  final String label;
}

/// Immutable log record stored in the ring buffer.
class AppLogEntry {
  const AppLogEntry({
    required this.timestamp,
    required this.tag,
    required this.message,
    this.details,
  });

  final DateTime timestamp;
  final AppLogTag tag;
  final String message;
  final Object? details;

  @override
  String toString() {
    final buffer = StringBuffer(
      '${timestamp.toIso8601String()} ${tag.label} $message',
    );
    if (details != null) {
      buffer.write(' | $details');
    }
    return buffer.toString();
  }
}

/// Singleton in-memory logger retaining the last 20 entries.
final class AppLogger {
  AppLogger._();

  static final AppLogger instance = AppLogger._();

  static const int _maxEntries = 20;

  final ListQueue<AppLogEntry> _entries = ListQueue<AppLogEntry>();

  UnmodifiableListView<AppLogEntry> get entries =>
      UnmodifiableListView(_entries);

  void log(
    AppLogTag tag,
    String message, {
    Object? details,
  }) {
    _entries.addLast(
      AppLogEntry(
        timestamp: DateTime.now(),
        tag: tag,
        message: message,
        details: details,
      ),
    );
    while (_entries.length > _maxEntries) {
      _entries.removeFirst();
    }
    // ignore: avoid_print
    print(_entries.last);
  }

  void chat(String message, {Object? details}) =>
      log(AppLogTag.chat, message, details: details);

  void rtc(String message, {Object? details}) =>
      log(AppLogTag.rtc, message, details: details);

  void schedule(String message, {Object? details}) =>
      log(AppLogTag.schedule, message, details: details);

  void auth(String message, {Object? details}) =>
      log(AppLogTag.auth, message, details: details);

  void clear() => _entries.clear();
}
