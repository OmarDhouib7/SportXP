import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/navigation/app_router.dart';
import 'package:sport_xp/core/providers/theme_mode_provider.dart';
import 'package:sport_xp/core/theme/app_theme.dart';

/// Widget racine de l'application SportXP.
class SportXpApp extends ConsumerWidget {
  const SportXpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'SportXP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
