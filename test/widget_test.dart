import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_xp/app/app.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/models/auth_session.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/repository_providers.dart';
import 'package:sport_xp/core/services/local_auth_service.dart';
import 'package:sport_xp/core/services/local_user_service.dart';
import 'package:sport_xp/core/storage/key_value_storage.dart';
import 'package:sport_xp/core/storage/token_storage.dart';
import 'package:sport_xp/core/storage/user_storage.dart';
import 'package:sport_xp/core/theme/app_theme.dart';
import 'package:sport_xp/core/widgets/async_value_widget.dart';

void main() {
  testWidgets(
    'Unauthenticated app transitions from Splash to Welcome and supports auth navigation',
    (tester) async {
      final storage = InMemoryKeyValueStorage();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            keyValueStorageProvider.overrideWithValue(storage),
          ],
          child: const SportXpApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bienvenue sur SportXP'), findsOneWidget);
      expect(find.text('Créer un compte'), findsOneWidget);

      final loginButton = find.text('J’ai déjà un compte · Se connecter');
      await tester.ensureVisible(loginButton);
      await tester.pumpAndSettle();
      await tester.tap(loginButton);
      await tester.pumpAndSettle();
      expect(find.text('Bon retour sur SportXP'), findsOneWidget);

      await tester.tap(find.text('Mot de passe oublié ?'));
      await tester.pumpAndSettle();
      expect(find.text('Réinitialiser votre mot de passe'), findsOneWidget);
    },
  );

  testWidgets(
    'Persisted authenticated session restores Dashboard, navigates tabs, and signs out',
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

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            keyValueStorageProvider.overrideWithValue(storage),
            localAuthServiceProvider.overrideWithValue(localAuth),
            authServiceProvider.overrideWithValue(localAuth),
            userServiceProvider.overrideWithValue(localUser),
          ],
          child: const SportXpApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bonjour, Alex'), findsOneWidget);
      expect(find.text('Course à pied'), findsOneWidget);

      await tester.tap(find.text('Séances'));
      await tester.pumpAndSettle();
      expect(find.text('Historique des séances'), findsOneWidget);
      expect(find.text('Aucune séance enregistrée'), findsOneWidget);

      await tester.tap(find.text('XP'));
      await tester.pumpAndSettle();
      expect(find.text('Votre progression commence ici'), findsOneWidget);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Alex Martin'), findsOneWidget);
      expect(find.text('alex@sportxp.app'), findsOneWidget);
      expect(find.text('Apparence'), findsOneWidget);

      // Sign out flow with confirmation dialog.
      final signOutButton = find.text('Se déconnecter');
      await tester.ensureVisible(signOutButton);
      await tester.pumpAndSettle();
      await tester.tap(signOutButton);
      await tester.pumpAndSettle();
      expect(find.text('Se déconnecter ?'), findsOneWidget);

      await tester.tap(find.text('Se déconnecter').last);
      await tester.pumpAndSettle();
      expect(find.text('Bienvenue sur SportXP'), findsOneWidget);
    },
  );

  testWidgets('AsyncValueWidget renders loading, error retry, empty, and data', (
    tester,
  ) async {
    var retried = false;

    Widget wrap(AsyncValue<List<String>> value) {
      return MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AsyncValueWidget<List<String>>(
            value: value,
            isEmpty: (items) => items.isEmpty,
            emptyBuilder: () => const Text('Aucun élément'),
            onRetry: () => retried = true,
            data: (items) => Text('Items: ${items.length}'),
          ),
        ),
      );
    }

    await tester.pumpWidget(wrap(const AsyncValue<List<String>>.loading()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(
      wrap(
        const AsyncValue<List<String>>.error(
          NetworkFailure(message: 'Hors ligne'),
          StackTrace.empty,
        ),
      ),
    );
    expect(find.text('Problème de connexion'), findsOneWidget);
    expect(find.text('Hors ligne'), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pump();
    expect(retried, isTrue);

    await tester.pumpWidget(
      wrap(const AsyncValue<List<String>>.data(<String>[])),
    );
    expect(find.text('Aucun élément'), findsOneWidget);

    await tester.pumpWidget(
      wrap(const AsyncValue<List<String>>.data(<String>['a', 'b'])),
    );
    expect(find.text('Items: 2'), findsOneWidget);
  });

  testWidgets(
    'Authenticated user can add a running activity, view details, and see XP progress',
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

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            keyValueStorageProvider.overrideWithValue(storage),
            localAuthServiceProvider.overrideWithValue(localAuth),
            authServiceProvider.overrideWithValue(localAuth),
            userServiceProvider.overrideWithValue(localUser),
          ],
          child: const SportXpApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ajouter une séance'));
      await tester.pumpAndSettle();
      expect(find.text('Nouvelle séance'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ex: 5.5'),
        '8.5',
      );
      await tester.pump();

      final saveButton = find.text('Enregistrer la séance');
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Dernières séances'), findsOneWidget);
      expect(find.text('8.5 km'), findsOneWidget);

      await tester.tap(find.text('XP'));
      await tester.pumpAndSettle();
      expect(find.text('Progression sur 7 jours'), findsOneWidget);
      expect(find.text('XP par activité'), findsOneWidget);
    },
  );
}
