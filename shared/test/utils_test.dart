import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('Validators', () {
    test('validateScheduleTime throws for past dates', () {
      expect(
        () => Validators.validateScheduleTime(
          DateTime.now().subtract(const Duration(minutes: 1)),
        ),
        throwsA(isA<ValidationException>()),
      );
    });

    test('validateNote rejects long text', () {
      expect(
        () => Validators.validateNote('x' * 141),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('AppLogger', () {
    test('keeps at most 20 entries', () {
      final logger = AppLogger.instance;
      logger.clear();
      for (var i = 0; i < 25; i++) {
        logger.chat('message $i');
      }
      expect(logger.entries.length, 20);
      expect(logger.entries.first.message, 'message 5');
      logger.clear();
    });
  });

}
