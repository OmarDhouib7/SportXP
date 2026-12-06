import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_xp/app/app.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/providers/core_providers.dart';
import 'package:sport_xp/core/storage/key_value_storage.dart';
import 'package:sport_xp/core/theme/app_theme.dart';
import 'package:sport_xp/core/widgets/async_value_widget.dart';

void main() {
  testWidgets('SportXpApp renders shell navigation and switches tabs', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          keyValueStorageProvider.overrideWithValue(InMemoryKeyValueStorage()),
        ],
        child: const SportXpApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fondation prête'), findsOneWidget);
    expect(find.text('Course à pied'), findsOneWidget);

    await tester.tap(find.text('Séances'));
    await tester.pumpAndSettle();
    expect(
      find.text('Disciplines prêtes pour la saisie de séances'),
      findsOneWidget,
    );

    await tester.tap(find.text('XP'));
    await tester.pumpAndSettle();
    expect(find.text('Module Progression prêt'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Apparence'), findsOneWidget);
  });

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
}
