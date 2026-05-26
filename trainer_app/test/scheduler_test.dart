import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('validateScheduleTime', () {
    test('throws for a time one minute in the past', () {
      final past = DateTime.now().subtract(const Duration(minutes: 1));

      expect(
        () => Validators.validateScheduleTime(past),
        throwsA(isA<ValidationException>()),
      );
    });

    test('passes for a future DateTime', () {
      final future = DateTime.now().add(const Duration(hours: 2));

      expect(() => Validators.validateScheduleTime(future), returnsNormally);
    });
  });
}
