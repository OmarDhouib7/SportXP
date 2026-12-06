import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sport_xp/core/providers/core_providers.dart';

/// Gère le thème actif (`system`, `light`, `dark`) avec persistance locale.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const String _storageKey = 'sportxp_theme_mode';

  @override
  ThemeMode build() {
    unawaited(_restoreThemeMode());
    return ThemeMode.system;
  }

  Future<void> _restoreThemeMode() async {
    final storage = ref.read(keyValueStorageProvider);
    final saved = await storage.getString(_storageKey);
    if (saved == null) {
      return;
    }

    final restored = ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
    state = restored;
  }

  /// Met à jour et persiste le mode d'apparence choisi par l'utilisateur.
  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final storage = ref.read(keyValueStorageProvider);
    await storage.setString(_storageKey, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
