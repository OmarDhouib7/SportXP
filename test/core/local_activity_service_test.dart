import 'package:flutter_test/flutter_test.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/paginated_response.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/models/xp_progression.dart';
import 'package:sport_xp/core/services/local_activity_service.dart';
import 'package:sport_xp/core/services/local_progression_service.dart';
import 'package:sport_xp/core/sports/sport_registry.dart';
import 'package:sport_xp/core/storage/activity_storage.dart';
import 'package:sport_xp/core/storage/key_value_storage.dart';
import 'package:sport_xp/core/storage/user_storage.dart';
import 'package:sport_xp/core/xp/xp_engine.dart';

void main() {
  late InMemoryKeyValueStorage kvStorage;
  late KeyValueUserStorage userStorage;
  late KeyValueActivityStorage activityStorage;
  late LocalActivityService activityService;
  late LocalProgressionService progressionService;

  setUp(() async {
    kvStorage = InMemoryKeyValueStorage();
    userStorage = KeyValueUserStorage(kvStorage);
    activityStorage = KeyValueActivityStorage(kvStorage);
    final registry = SportRegistry();
    const xpEngine = XpEngine();

    await userStorage.saveActiveUserId('usr-1');
    await userStorage.saveActiveProfile(
      UserProfile(
        id: 'usr-1',
        displayName: 'Alex',
        email: 'alex@sportxp.app',
        createdAt: DateTime.utc(2026, 12, 2),
      ),
    );

    activityService = LocalActivityService(
      activityStorage,
      userStorage,
      registry,
      xpEngine,
      simulatedDelay: Duration.zero,
    );
    progressionService = LocalProgressionService(
      activityStorage,
      userStorage,
      xpEngine,
    );
  });

  test('creates, filters, updates, and deletes multi-sport activities with XP', () async {
    final runningDraft = ActivitySession(
      id: '',
      userId: '',
      sportId: 'running',
      startedAt: DateTime.utc(2026, 12, 4, 8),
      duration: const Duration(minutes: 35),
      effort: PerceivedEffort.moderate,
      metrics: const <String, double>{'distance_km': 6.0},
    );

    final createdRun = await activityService.createActivity(runningDraft);
    expect(createdRun.isSuccess, isTrue);
    final savedRun = (createdRun as Success<ActivitySession>).data;
    expect(savedRun.xpEarned, greaterThan(0));
    expect(savedRun.xpBreakdown, isNotNull);

    final strengthDraft = ActivitySession(
      id: '',
      userId: '',
      sportId: 'strength',
      startedAt: DateTime.utc(2026, 12, 5, 18),
      duration: const Duration(minutes: 45),
      effort: PerceivedEffort.challenging,
      metrics: const <String, double>{'sets': 8, 'repetitions': 80},
      metadata: <String, dynamic>{
        ActivitySession.metaExercises: <Map<String, dynamic>>[
          const StrengthExerciseEntry(
            name: 'Squat',
            sets: 4,
            repetitions: 10,
            weightKg: 60,
          ).toJson(),
        ],
      },
    );

    final createdStrength = await activityService.createActivity(strengthDraft);
    expect(createdStrength.isSuccess, isTrue);

    // Filtrer uniquement par musculation
    final filteredResult =
        await activityService.fetchActivities(sportId: 'strength');
    final filteredList =
        (filteredResult as Success<PaginatedResponse<ActivitySession>>).data;
    expect(filteredList.items.length, equals(1));
    expect(filteredList.items.first.strengthExercises.first.name, equals('Squat'));

    // Modifier la durée de la course -> recalcule les XP
    final editedRun = savedRun.copyWith(duration: const Duration(minutes: 55));
    final updatedResult = await activityService.updateActivity(editedRun);
    final updatedRun = (updatedResult as Success<ActivitySession>).data;
    expect(updatedRun.xpEarned, greaterThan(savedRun.xpEarned));

    // Progression locale synchronisée
    final progResult = await progressionService.fetchProgressionSummary();
    final progression = (progResult as Success<UserProgression>).data;
    expect(
      progression.totalXp,
      equals(
        updatedRun.xpEarned +
            (createdStrength as Success<ActivitySession>).data.xpEarned,
      ),
    );

    // Suppression
    final deleteResult = await activityService.deleteActivity(savedRun.id);
    expect(deleteResult.isSuccess, isTrue);

    final remainingResult = await activityService.fetchActivities();
    final remaining =
        (remainingResult as Success<PaginatedResponse<ActivitySession>>).data;
    expect(remaining.items.length, equals(1));
  });
}
