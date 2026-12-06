import 'package:flutter_test/flutter_test.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/consistency_status.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/sports/built_in_sports.dart';
import 'package:sport_xp/core/sports/sport_registry.dart';
import 'package:sport_xp/core/xp/xp_engine.dart';
import 'package:sport_xp/core/xp/xp_rules_config.dart';

void main() {
  const engine = XpEngine();
  final registry = SportRegistry();

  ActivitySession makeSession({
    required String id,
    required DateTime startedAt,
    String sportId = 'running',
    int minutes = 30,
    PerceivedEffort effort = PerceivedEffort.moderate,
    Map<String, double> metrics = const <String, double>{},
    Map<String, dynamic> metadata = const <String, dynamic>{},
    int xpEarned = 0,
  }) {
    return ActivitySession(
      id: id,
      userId: 'usr-1',
      sportId: sportId,
      startedAt: startedAt,
      duration: Duration(minutes: minutes),
      effort: effort,
      metrics: metrics,
      metadata: metadata,
      xpEarned: xpEarned,
    );
  }

  group('XpEngine - calculation rules', () {
    test('returns 0 XP when duration is below minimum valid threshold', () {
      final session = makeSession(
        id: 's1',
        startedAt: DateTime(2026, 12, 6, 9),
        minutes: 3,
      );

      final breakdown = engine.calculateSessionXp(
        XpEvaluationContext(
          session: session,
          sportDefinition: BuiltInSports.running,
        ),
      );

      expect(breakdown.totalXp, equals(0));
      expect(breakdown.participationXp, equals(0));
    });

    test('rewards participation even for gentle recovery yoga session', () {
      final session = makeSession(
        id: 'yoga-1',
        sportId: 'mobility',
        startedAt: DateTime(2026, 12, 6, 9),
        minutes: 20,
        effort: PerceivedEffort.recovery,
        metadata: const <String, dynamic>{
          ActivitySession.metaSessionType: 'Vinyasa',
        },
      );

      final breakdown = engine.calculateSessionXp(
        XpEvaluationContext(
          session: session,
          sportDefinition: BuiltInSports.mobility,
        ),
      );

      expect(breakdown.participationXp, equals(engine.rules.baseParticipationXp));
      expect(breakdown.effortDurationXp, greaterThan(0));
      expect(breakdown.totalXp, greaterThan(engine.rules.baseParticipationXp));
    });

    test('applies diminishing returns and daily healthy cap to prevent overtraining', () {
      final day = DateTime(2026, 12, 6, 8);
      final normal60 = makeSession(
        id: 'r-60',
        startedAt: day,
        minutes: 60,
      );
      final extreme180 = makeSession(
        id: 'r-180',
        startedAt: day,
        minutes: 180,
        effort: PerceivedEffort.peak,
      );

      final xp60 = engine.calculateSessionXp(
        XpEvaluationContext(
          session: normal60,
          sportDefinition: BuiltInSports.running,
        ),
      );
      final xp180 = engine.calculateSessionXp(
        XpEvaluationContext(
          session: extreme180,
          sportDefinition: BuiltInSports.running,
        ),
      );

      // 180 min ne doit pas rapporter 3x plus qu'une séance de 60 min grâce
      // aux rendements décroissants au-delà de 60 min et au plafond à 120 min.
      expect(xp180.totalXp, lessThan(xp60.totalXp * 1.5));
      expect(xp180.totalXp, lessThanOrEqualTo(engine.rules.defaultDailyHealthyCapXp));

      // Avec un plafond journalier configuré plus bas, le plafonnement est signalé.
      const strictCapEngine = XpEngine(
        rules: XpRulesConfig(defaultDailyHealthyCapXp: 150),
      );
      final capped = strictCapEngine.calculateSessionXp(
        XpEvaluationContext(
          session: extreme180,
          sportDefinition: BuiltInSports.running,
        ),
      );
      expect(capped.capApplied, isTrue);
      expect(capped.totalXp, equals(200));
      final cappedMobility = strictCapEngine.calculateSessionXp(
        XpEvaluationContext(
          session: extreme180.copyWith(sportId: 'mobility'),
          sportDefinition: BuiltInSports.mobility,
        ),
      );
      expect(cappedMobility.capApplied, isTrue);
      expect(cappedMobility.totalXp, equals(160));
    });

    test('caps cumulative XP across multiple sessions on the same day', () {
      final morning = makeSession(
        id: 'm1',
        startedAt: DateTime(2026, 12, 6, 8),
        minutes: 60,
        xpEarned: 180,
      );
      final evening = makeSession(
        id: 'm2',
        sportId: 'cycling',
        startedAt: DateTime(2026, 12, 6, 18),
        minutes: 60,
      );

      final breakdown = engine.calculateSessionXp(
        XpEvaluationContext(
          session: evening,
          sportDefinition: BuiltInSports.cycling,
          existingSessions: <ActivitySession>[morning],
        ),
      );

      expect(
        morning.xpEarned + breakdown.totalXp,
        lessThanOrEqualTo(engine.rules.defaultDailyHealthyCapXp),
      );
      expect(breakdown.capApplied, isTrue);
    });

    test('awards consistency bonus and weekly goal bonus for regular practice', () {
      final day1 = makeSession(
        id: 'd1',
        startedAt: DateTime(2026, 12, 1, 9),
        xpEarned: 80,
      );
      final day2 = makeSession(
        id: 'd2',
        startedAt: DateTime(2026, 12, 3, 9),
        xpEarned: 85,
      );
      final day3 = makeSession(
        id: 'd3',
        startedAt: DateTime(2026, 12, 5, 9),
      );

      final profile = UserProfile(
        id: 'usr-1',
        displayName: 'Alex',
        email: 'alex@sportxp.app',
        createdAt: DateTime(2026, 11, 2),
      );

      final breakdown = engine.calculateSessionXp(
        XpEvaluationContext(
          session: day3,
          sportDefinition: BuiltInSports.running,
          existingSessions: <ActivitySession>[day1, day2],
          userProfile: profile,
        ),
      );

      // 3 jours actifs * 5 XP + 15 XP objectif hebdomadaire = 30 XP
      expect(
        breakdown.consistencyBonusXp,
        equals(3 * engine.rules.consistencyBonusPerActiveDay + engine.rules.weeklyGoalBonusXp),
      );
    });

    test('awards diversity bonus when practicing multiple distinct sports in 7 days', () {
      final run = makeSession(
        id: 'd1',
        startedAt: DateTime(2026, 12, 2, 9),
        xpEarned: 80,
      );
      final swim = makeSession(
        id: 'd2',
        sportId: 'swimming',
        startedAt: DateTime(2026, 12, 4, 9),
        xpEarned: 90,
      );
      final yoga = makeSession(
        id: 'd3',
        sportId: 'mobility',
        startedAt: DateTime(2026, 12, 6, 9),
      );

      final twoSports = engine.calculateSessionXp(
        XpEvaluationContext(
          session: swim,
          sportDefinition: BuiltInSports.swimming,
          existingSessions: <ActivitySession>[run],
        ),
      );
      final threeSports = engine.calculateSessionXp(
        XpEvaluationContext(
          session: yoga,
          sportDefinition: BuiltInSports.mobility,
          existingSessions: <ActivitySession>[run, swim],
        ),
      );

      expect(
        twoSports.diversityBonusXp,
        equals(engine.rules.diversityTwoSportsBonusXp),
      );
      expect(
        threeSports.diversityBonusXp,
        equals(engine.rules.diversityThreePlusSportsBonusXp),
      );
    });

    test('awards personal progression bonus relative to user own baseline', () {
      final h1 = makeSession(
        id: 'h1',
        startedAt: DateTime(2026, 11, 20, 9),
        metrics: const <String, double>{'distance_km': 4.0},
        xpEarned: 80,
      );
      final h2 = makeSession(
        id: 'h2',
        startedAt: DateTime(2026, 11, 24, 9),
        metrics: const <String, double>{'distance_km': 4.2},
        xpEarned: 80,
      );
      final progress = makeSession(
        id: 'h3',
        startedAt: DateTime(2026, 11, 28, 9),
        minutes: 35,
        metrics: const <String, double>{'distance_km': 5.0},
      );

      final breakdown = engine.calculateSessionXp(
        XpEvaluationContext(
          session: progress,
          sportDefinition: BuiltInSports.running,
          existingSessions: <ActivitySession>[h1, h2],
        ),
      );

      expect(
        breakdown.personalProgressBonusXp,
        equals(engine.rules.personalProgressBonusXp),
      );
    });

    test('supports custom configurable rules', () {
      const customEngine = XpEngine(
        rules: XpRulesConfig(baseParticipationXp: 50),
      );

      final breakdown = customEngine.calculateSessionXp(
        XpEvaluationContext(
          session: makeSession(
            id: 'c1',
            startedAt: DateTime(2026, 12, 6, 9),
            minutes: 10,
          ),
          sportDefinition: BuiltInSports.running,
        ),
      );

      expect(breakdown.participationXp, equals(50));
    });
  });

  group('XpEngine - levels, consistency and stats', () {
    test('evaluates recovery balance and recommends rest when over-scheduling', () {
      final monday = DateTime(2026, 11, 30); // Lundi
      final sixDays = List<ActivitySession>.generate(
        6,
        (index) => makeSession(
          id: 'w-$index',
          startedAt: monday.add(Duration(days: index, hours: 8)),
          xpEarned: 90,
        ),
      );

      final status = engine.evaluateConsistency(
        sessions: sixDays,
        now: monday.add(const Duration(days: 5)),
      );

      expect(status.activeDaysThisWeek, equals(6));
      expect(status.balanceState, equals(RecoveryBalanceState.restRecommended));
    });

    test('computes personal stats, sport breakdown and 7-day timeline', () {
      final now = DateTime(2026, 12, 6);
      final sessions = <ActivitySession>[
        makeSession(
          id: '1',
          startedAt: DateTime(2026, 12, 4, 8),
          minutes: 40,
          xpEarned: 110,
        ),
        makeSession(
          id: '2',
          sportId: 'strength',
          startedAt: DateTime(2026, 12, 5, 18),
          minutes: 50,
          xpEarned: 130,
        ),
        makeSession(
          id: '3',
          sportId: 'other',
          startedAt: DateTime(2026, 12, 6, 10),
          minutes: 60,
          metadata: const <String, dynamic>{
            ActivitySession.metaCustomSportName: 'Escalade',
          },
          xpEarned: 140,
        ),
      ];

      final progression = engine.buildUserProgression(sessions: sessions);
      expect(progression.totalXp, equals(380));
      expect(progression.levelInfo.level, greaterThan(1));

      final stats = engine.computePersonalStats(
        sessions: sessions,
        registry: registry,
        now: now,
      );
      expect(stats.totalSessions, equals(3));
      expect(stats.distinctSportsCount, equals(3));
      expect(stats.totalDuration.inMinutes, equals(150));
      expect(stats.xpTimeline.length, equals(7));
      expect(stats.sportSummaries.first.displayName, equals('Escalade'));
    });
  });
}
