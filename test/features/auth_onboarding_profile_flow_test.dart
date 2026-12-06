import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_xp/app/app.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/providers/repository_providers.dart';
import 'package:sport_xp/core/services/local_auth_service.dart';
import 'package:sport_xp/core/services/local_user_service.dart';
import 'package:sport_xp/core/storage/key_value_storage.dart';
import 'package:sport_xp/core/storage/user_storage.dart';

void main() {
  testWidgets(
    'End-to-end flow: Register -> Onboarding -> Dashboard -> Profile -> Edit Profile',
    (tester) async {
      final storage = InMemoryKeyValueStorage();
      final userStorage = KeyValueUserStorage(storage);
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

      // 1. Welcome -> Register
      await tester.tap(find.text('Créer un compte'));
      await tester.pumpAndSettle();
      expect(find.text('Créez votre profil SportXP'), findsOneWidget);

      // Submit empty form to trigger validation errors.
      final submitRegister = find.text('Créer mon compte');
      await tester.ensureVisible(submitRegister);
      await tester.pumpAndSettle();
      await tester.tap(submitRegister);
      await tester.pumpAndSettle();
      expect(find.text('Le prénom est obligatoire.'), findsOneWidget);

      // Fill registration form.
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Camille');
      await tester.enterText(fields.at(1), 'Durand');
      await tester.enterText(fields.at(2), 'camille@sportxp.app');
      await tester.enterText(fields.at(3), 'Sportxp1');
      await tester.enterText(fields.at(4), 'Sportxp1');

      await tester.ensureVisible(submitRegister);
      await tester.pumpAndSettle();
      await tester.tap(submitRegister);
      await tester.pumpAndSettle();

      // 2. Onboarding Step 1: Presentation
      expect(find.text('Bienvenue, Camille !'), findsOneWidget);
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();

      // Onboarding Step 2: Sports selection
      expect(find.text('Quels sports pratiquez-vous ?'), findsOneWidget);
      await tester.tap(find.text('Musculation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();

      // Onboarding Step 3: Goals
      expect(find.text('Vos objectifs sportifs'), findsOneWidget);
      await tester.tap(find.text('Développer mon endurance'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();

      // Onboarding Step 4: Sport level
      expect(find.text('Votre niveau sportif actuel'), findsOneWidget);
      await tester.tap(find.text('Intermédiaire'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terminer'));
      await tester.pumpAndSettle();

      // 3. Dashboard after onboarding
      expect(find.text('Bonjour, Camille'), findsOneWidget);
      expect(find.text('Musculation'), findsOneWidget);

      // 4. Profile -> Edit Profile
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text('Camille Durand'), findsOneWidget);
      expect(find.text('Niveau sportif : Intermédiaire'), findsOneWidget);

      await tester.tap(find.text('Modifier mes informations'));
      await tester.pumpAndSettle();
      expect(find.text('Modifier le profil'), findsOneWidget);

      final editFields = find.byType(TextFormField);
      await tester.enterText(editFields.at(0), 'Camille-Anne');
      final saveButton = find.text('Enregistrer les modifications');
      final editScrollable = find
          .ancestor(
            of: saveButton,
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.drag(editScrollable, const Offset(0, -1200));
      await tester.pumpAndSettle();
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Profil mis à jour avec succès.'), findsOneWidget);
      expect(find.text('Modifier le profil'), findsNothing);
      expect(find.text('Camille-Anne Durand'), findsOneWidget);
    },
  );
}
