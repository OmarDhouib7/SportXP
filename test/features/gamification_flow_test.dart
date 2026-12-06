import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_xp/app/app.dart';
import 'package:sport_xp/core/models/auth_session.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/repository_providers.dart';
import 'package:sport_xp/core/services/local_activity_service.dart';
import 'package:sport_xp/core/services/local_auth_service.dart';
import 'package:sport_xp/core/services/local_user_service.dart';
import 'package:sport_xp/core/sports/sport_registry.dart';
import 'package:sport_xp/core/storage/activity_storage.dart';
import 'package:sport_xp/core/storage/key_value_storage.dart';
import 'package:sport_xp/core/storage/token_storage.dart';
import 'package:sport_xp/core/storage/user_storage.dart';
import 'package:sport_xp/core/xp/xp_engine.dart';

void main() {
  testWidgets(
    'Phase 4 flow: recovery quick-action, badge unlock, level-up celebration, streak calendar & profile sync',
    (tester) async {
      final storage = InMemoryKeyValueStorage();
      final tokenStorage = KeyValueTokenStorage(storage);
      final userStorage = KeyValueUserStorage(storage);

      await tokenStorage.saveTokens(
        AuthTokens(
          accessToken: 'test_access',
          refreshToken: 'test_refresh',
          expiresAt: DateTime.now().toUtc().add(const Duration(days: 1)),
        ),
      );
      await userStorage.saveActiveUserId('usr-1');
      await userStorage.saveActiveProfile(
        UserProfile(
          id: 'usr-1',
          firstName: 'Alex',
          lastName: 'Martin',
          displayName: 'Alex Martin',
          email: 'alex@sportxp.app',
          preferredSportIds: const <String>['running', 'mobility'],
          goals: const <SportGoalType>[SportGoalType.regularity],
          sportLevel: SportLevel.intermediate,
          onboardingCompleted: true,
          createdAt: DateTime.utc(2026, 12, 6),
        ),
      );

      final localAuth = LocalAuthService(
        storage,
        userStorage,
        simulatedDelay: Duration.zero,
      );
      final localUser = LocalUserService(
        userStorage,
        localAuthService: localAuth,
        simulatedDelay: Duration.zero,
      );
      final activityStorage = KeyValueActivityStorage(storage);
      final localActivity = LocalActivityService(
        activityStorage,
        userStorage,
        SportRegistry(),
        const XpEngine(),
        simulatedDelay: Duration.zero,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            keyValueStorageProvider.overrideWithValue(storage),
            activityStorageProvider.overrideWithValue(activityStorage),
            localAuthServiceProvider.overrideWithValue(localAuth),
            authServiceProvider.overrideWithValue(localAuth),
            userServiceProvider.overrideWithValue(localUser),
            activityServiceProvider.overrideWithValue(localActivity),
          ],
          child: const SportXpApp(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Dashboard renders Phase 4 sections
      expect(find.text('Bonjour, Alex'), findsOneWidget);
      expect(find.text('Statistiques de la semaine'), findsOneWidget);
      expect(find.text('Objectifs personnels'), findsOneWidget);
      expect(find.text('Récupération & Bien-être'), findsOneWidget);
      expect(find.text('Encore 120 XP pour le niveau 2'), findsOneWidget);

      // 2. Tap Stretching recovery quick-chip -> opens prefilled Yoga & Mobilité form
      final stretchingChip = find.text('Stretching');
      await tester.ensureVisible(stretchingChip);
      await tester.pumpAndSettle();
      await tester.tap(stretchingChip);
      await tester.pumpAndSettle();
      expect(find.text('Nouvelle séance'), findsOneWidget);

      final saveBtn = find.text('Enregistrer la séance');
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      // Non-blocking notification banner should appear on Dashboard
      expect(find.textContaining('Badge débloqué'), findsOneWidget);

      // Let the transient SnackBar finish before tapping buttons near bottom
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // 3. Log a 60-min running session to cross 120 XP and trigger Level-Up dialog!
      final addSessionBtn = find.text('Ajouter une séance');
      await tester.ensureVisible(addSessionBtn);
      await tester.pumpAndSettle();
      await tester.tap(addSessionBtn);
      await tester.pumpAndSettle();

      final sixtyMin = find.text('60 min');
      await tester.ensureVisible(sixtyMin);
      await tester.pumpAndSettle();
      await tester.tap(sixtyMin);
      await tester.pump();
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      // Animated Level-Up Celebration Dialog appears!
      expect(find.text('Niveau supérieur atteint !'), findsOneWidget);
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();

      // 4. Progression tab shows Streak Calendar, Recovery, Badges, and Chart
      await tester.tap(find.text('XP'));
      await tester.pumpAndSettle();
      expect(find.text('Régularité & Calendrier'), findsOneWidget);
      expect(find.text('Badges & Récompenses'), findsOneWidget);
      expect(find.text('Premier entraînement'), findsOneWidget);
      expect(find.text('Récupération active'), findsOneWidget);

      // 5. Profile tab shows synced level & unlocked badges summary
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Progression & Succès'), findsOneWidget);
      expect(find.textContaining('Niveau 2'), findsOneWidget);
    },
  );
}
