import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_xp/core/sports/sport_definition.dart';
import 'package:sport_xp/core/sports/sport_registry.dart';

void main() {
  group('SportRegistry', () {
    test('registers built-in sports at initialization', () {
      final registry = SportRegistry();

      expect(registry.activeSports.length, greaterThanOrEqualTo(5));
      expect(registry.findById('running'), isNotNull);
      expect(registry.findById('strength'), isNotNull);
    });

    test('allows adding a new sport dynamically without modifying core models', () {
      final registry = SportRegistry();
      const padel = SportDefinition(
        id: 'padel',
        name: 'Padel',
        category: SportCategory.racket,
        icon: Icons.sports_tennis_rounded,
        accentColor: Colors.orange,
        metrics: <SportMetricDefinition>[
          SportMetricDefinition(
            id: 'sets_won',
            label: 'Sets gagnés',
            unit: SportMetricUnit.sets,
            isPrimary: true,
          ),
        ],
        xpConfig: SportXpConfig(
          baseXpPerMinute: 2.1,
          dailyHealthyCapXp: 180,
        ),
      );

      registry.register(padel);

      final resolved = registry.findById('padel');
      expect(resolved, equals(padel));
      expect(resolved?.primaryMetric?.unitSymbol, equals('séries'));
    });

    test('provides safe fallback for unknown remote sport ids', () {
      final registry = SportRegistry();

      final fallback = registry.resolveOrFallback('climbing_boulder');
      expect(fallback.id, equals('climbing_boulder'));
      expect(fallback.name, equals('climbing_boulder'));
    });
  });
}
