import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinsole/core/database/app_database.dart';
import 'package:coinsole/core/theme/app_color.dart';
import 'package:coinsole/features/auth/presentation/controllers/auth_controller.dart';
import 'package:coinsole/features/auth/presentation/controllers/auto_lock_controller.dart';
import 'package:coinsole/features/auth/presentation/states/auth_state.dart';
import 'package:coinsole/features/backup/application/auto_backup_coordinator.dart';
import 'package:coinsole/features/dashboard/presentation/states/dashboard_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'core/cache/cache_store.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  await container.read(appDatabaseProvider).seedDefaultCategoriesIfEmpty();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const CoinsoleApp(),
    ),
  );
}

class CoinsoleApp extends ConsumerStatefulWidget {
  const CoinsoleApp({super.key});

  @override
  ConsumerState<CoinsoleApp> createState() => _CoinsoleAppState();
}

class _CoinsoleAppState extends ConsumerState<CoinsoleApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final coordinator = ref.read(autoBackupCoordinatorProvider);
    switch (state) {
      case AppLifecycleState.paused:
        ref.read(autoLockControllerProvider.notifier).onPaused();
        unawaited(coordinator.flush());
      case AppLifecycleState.resumed:
        ref.read(autoLockControllerProvider.notifier).onResumed();
        ref.invalidate(todayProvider);
        unawaited(coordinator.onResume());
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Remove the native splash once we know where to route (no longer unknown).
    ref.listen(authControllerProvider, (previous, next) {
      if (next is! AuthUnknown) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          FlutterNativeSplash.remove();
        });
      }
    });

    return SkeletonizerConfig(
      data: SkeletonizerConfigData.dark().copyWith(
        // preset tema gelap
        effect: const ShimmerEffect(
          baseColor: AppColors.surfaceVariant,
          highlightColor: AppColors.border, // lebih terang dari base
          duration: Duration(milliseconds: 1100),
        ),
        textBorderRadius: const TextBoneBorderRadius(
          BorderRadius.all(Radius.circular(0)),
        ),
      ),
      child: MaterialApp.router(
        title: 'Coinsole',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        routerConfig: ref.watch(routerProvider),
      ),
    );
  }
}
