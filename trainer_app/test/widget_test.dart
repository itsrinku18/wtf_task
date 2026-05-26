import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared/shared.dart';

import 'package:trainer_app/features/auth/login_screen.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Hive.init('test_trainer');
    registerSharedHiveAdapters();
    await Hive.openBox<dynamic>('auth');
  });

  testWidgets('Login screen shows Login as Aarav', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TrainerLoginScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Login as Aarav'), findsOneWidget);
  });
}
