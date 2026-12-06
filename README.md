# SportXP — Fondation Technique Flutter

Application mobile multi-sport qui transforme chaque progrès sportif en points XP, en encourageant la régularité, l'effort juste et la récupération sans glorifier le surmenage.

## Prérequis

- Flutter SDK `3.47.x` (Dart `3.13.x`)
- Un émulateur Android/iOS, Chrome (Web) ou Windows Desktop

## Lancer le projet

```bash
flutter pub get
flutter run
```

Avec configuration d'environnement :

```bash
flutter run --dart-define=SPORTXP_ENV=staging --dart-define=SPORTXP_API_URL=https://staging-api.sportxp.app/v1
```

## Vérifications qualité

```bash
flutter analyze
flutter test
```

## Structure du projet

```text
lib/
├── main.dart                     # Point d'entrée
├── app/                          # Bootstrap, widget racine et configuration d'environnement
├── core/
│   ├── error/                    # AppFailure (sealed), Result<T>, ErrorMapper
│   ├── logging/                  # AppLogger structuré
│   ├── models/                   # Modèles immuables (UserProfile, ActivitySession, XpProgression...)
│   ├── navigation/               # GoRouter + constantes de routes
│   ├── network/                  # ApiClient, DioApiClient, endpoints, intercepteurs
│   ├── providers/                # Injection de dépendances Riverpod
│   ├── repositories/             # Contrats et implémentations Repository
│   ├── services/                 # Contrats et clients REST
│   ├── sports/                   # Architecture extensible multi-sport (SportDefinition, SportRegistry)
│   ├── storage/                  # KeyValueStorage & TokenStorage
│   ├── theme/                    # Design System (couleurs, typo, espacements, ThemeExtension)
│   └── widgets/                  # Composants UI réutilisables et gestion d'états async
└── features/                     # Modules organisés par fonctionnalité (coques Phase 1)
```

## Ajouter un nouveau sport

1. Créer un `SportDefinition` (id, nom, catégorie, icône, couleur, liste de `SportMetricDefinition` et `SportXpConfig`).
2. L'enregistrer dans `SportRegistry` (via `BuiltInSports` ou dynamiquement depuis l'API `/sports`).
3. Aucune modification requise sur `ActivitySession`, les repositories ou les widgets génériques (`SportIconBadge`, `SportChip`).

## Documentation par phase

- [Phase 2 — Authentification, Onboarding & Profil Utilisateur](docs/phase2_auth_onboarding_profile.md)
- [Phase 4 — Gamification, Progression & Intégration Finale](docs/phase4_gamification_integration.md)
