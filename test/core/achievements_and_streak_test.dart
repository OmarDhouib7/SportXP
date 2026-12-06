import 'package:flutter_test/flutter_test.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/sports/sport_registry.dart';
import 'package:sport_xp/core/xp/achievements.dart';
import 'package:sport_xp/core/xp/streak_calculator.dart';

void main() {
  final registry = SportRegistry();
  const achievementEngine = AchievementEngine();
  const streakCalculator = StreakCalculator();

  ActivitySession makeSession({
    required String id,
    required DateTime startedAt,
    String sportId = 'running',
    int minutes = 30,
    PerceivedEffort effort = PerceivedEffort.moderate,
    int xpEarned = 80,
    Map<String, dynamic> metadata = const <String, dynamic>{},
  }) {
    return ActivitySession(
      id: id,
      userId: 'usr-1',
      sportId: sportId,
      startedAt: startedAt,
      duration: Duration(minutes: minutes),
      effort: effort,
      metadata: metadata,
      xpEarned: xpEarned,
    );
  }

  group('AchievementEngine', () {
    test('unlocks all 6 badges automatically as user progresses', () {
      // 1 session: Premier entraînement
      final oneSession = <ActivitySession>[
        makeSession(id: '1', startedAt: DateTime(2026, 12, 1, 8)),
      ];
      final afterOne = achievementEngine.evaluate(
        sessions: oneSession,
        registry: registry,
      );
      expect(
        afterOne
            .firstWhere((a) => a.definition.id == AchievementEngine.firstWorkoutId)
            .isUnlocked,
        isTrue,
      );
      expect(
        afterOne
            .firstWhere((a) => a.definition.id == AchievementEngine.fiveActiveDaysId)
            .isUnlocked,
        isFalse,
      );

      // 10 sessions across 6 distinct days, 3+ sports, and 1 recovery session
      final tenSessions = <ActivitySession>[
        makeSession(id: '1', startedAt: DateTime(2026, 12, 1, 8)),
        makeSession(id: '2', startedAt: DateTime(2026, 12, 1, 18)),
        makeSession(id: '3', startedAt: DateTime(2026, 12, 2, 8), sportId: 'cycling'),
        makeSession(id: '4', startedAt: DateTime(2026, 12, 3, 8), sportId: 'strength'),
        makeSession(
          id: '5',
          startedAt: DateTime(2026, 12, 4, 8),
          sportId: 'mobility',
          effort: PerceivedEffort.recovery,
          metadata: const <String, dynamic>{
            ActivitySession.metaSessionType: 'Stretching',
          },
        ),
        makeSession(id: '6', startedAt: DateTime(2026, 12, 5, 8), sportId: 'swimming'),
        makeSession(id: '7', startedAt: DateTime(2026, 12, 5, 19)),
        makeSession(id: '8', startedAt: DateTime(2026, 12, 6, 8), sportId: 'cycling'),
        makeSession(id: '9', startedAt: DateTime(2026, 12, 6, 12), sportId: 'strength'),
        makeSession(id: '10', startedAt: DateTime(2026, 12, 6, 18)),
      ];

      final evaluated = achievementEngine.evaluate(
        sessions: tenSessions,
        registry: registry,
      );

      expect(evaluated.length, equals(6));
      for (final badge in evaluated) {
        expect(
          badge.isUnlocked,
          isTrue,
          reason: '${badge.definition.title} should be unlocked',
        );
        expect(badge.unlockedAt, isNotNull);
      }
    });
  });

  group('StreakCalculator', () {
    test('keeps current streak alive when user rested today after yesterday activity', () {
      final now = DateTime(2026, 12, 6, 10);
      final sessions = <ActivitySession>[
        makeSession(id: '1', startedAt: DateTime(2026, 12, 3, 9)),
        makeSession(id: '2', startedAt: DateTime(2026, 12, 4, 9)),
        makeSession(
          id: '3',
          startedAt: DateTime(2026, 12, 5, 9),
          sportId: 'mobility',
          effort: PerceivedEffort.recovery,
        ),
      ];

      final status = streakCalculator.evaluate(
        sessions: sessions,
        registry: registry,
        now: now,
      );

      expect(status.currentDayStreak, equals(3));
      expect(status.bestDayStreak, equals(3));
      expect(status.isActiveToday, isFalse);
      expect(status.recoverySessionsCount, equals(1));
      expect(status.totalActiveDays, equals(3));
    });

    test('computes best streak separately from current streak and warns gently on over-scheduling', () {
      final now = DateTime(2026, 12, 6, 10);
      // 4-day streak in Nov, plus 6 consecutive days this week (Mon..Sat)
      final sessions = <ActivitySession>[
        makeSession(id: 'old-1', startedAt: DateTime(2026, 11, 10, 8)),
        makeSession(id: 'old-2', startedAt: DateTime(2026, 11, 11, 8)),
        for (var i = 0; i < 6; i++)
          makeSession(
            id: 'w-$i',
            startedAt: DateTime(2026, 11, 30 + i, 8),
          ),
      ];

      final status = streakCalculator.evaluate(
        sessions: sessions,
        registry: registry,
        now: now,
      );

      expect(status.bestDayStreak, equals(6));
      expect(status.encouragementMessage, contains('repos'));
    });
  });
}
