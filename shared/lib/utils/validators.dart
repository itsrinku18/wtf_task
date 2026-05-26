/// Thrown when user input fails validation.
class ValidationException implements Exception {
  const ValidationException(this.message);

  final String message;

  @override
  String toString() => 'ValidationException: $message';
}

/// Form and scheduling validators.
abstract final class Validators {
  static const int maxNoteLength = 140;

  /// Throws [ValidationException] if [scheduledFor] is in the past.
  static void validateScheduleTime(DateTime scheduledFor) {
    final now = DateTime.now();
    if (scheduledFor.isBefore(now)) {
      throw const ValidationException(
        'Scheduled time must be in the future.',
      );
    }
  }

  /// Throws [ValidationException] if [note] exceeds 140 characters or is blank.
  static void validateNote(String note) {
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException('Note cannot be empty.');
    }
    if (trimmed.length > maxNoteLength) {
      throw ValidationException(
        'Note must be at most $maxNoteLength characters '
        '(current: ${trimmed.length}).',
      );
    }
  }
}
