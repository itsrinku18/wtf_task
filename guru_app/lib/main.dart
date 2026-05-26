import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared/shared.dart';

import 'core/constants.dart';
import 'router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  registerSharedHiveAdapters();
  runApp(
    ProviderScope(
      overrides: [
        agoraAppIdProvider.overrideWithValue(kAgoraAppId),
      ],
      child: const GuruApp(),
    ),
  );
}

class GuruApp extends ConsumerWidget {
  const GuruApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Guru',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.guru().copyWith(
        colorScheme: AppTheme.guru().colorScheme.copyWith(
              primary: kGuruPrimary,
              secondary: kGuruPrimary,
            ),
      ),
      routerConfig: router,
    );
  }
}
