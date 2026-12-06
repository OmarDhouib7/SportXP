# SportXP — Phase 2 : Authentification, Onboarding & Profil Utilisateur

Ce document récapitule les évolutions apportées lors de la Phase 2 tout en préservant l'architecture, le Design System et les composants réutilisables de la Phase 1.

---

## 1. Modifications & Fichiers créés

### Couche `core/`
- **Modèles (`lib/core/models/user_profile.dart`)** : enrichissement rétro-compatible de `UserProfile` et ajout des contrats métier pour l'onboarding, le profil et le futur moteur XP.
- **Sports (`lib/core/sports/built_in_sports.dart`)** : ajout du sport `BuiltInSports.other` (`Autres sports`) dans le catalogue initial.
- **Validation (`lib/core/validation/form_validators.dart`)** : création des validateurs réutilisables (`name`, `email`, `loginPassword`, `newPassword`, `confirmPassword`, `optionalImageUrl`).
- **Réseau & Configuration (`lib/core/network/api_endpoints.dart`, `lib/app/config/app_env.dart`)** :
  - Ajout des endpoints `/auth/forgot-password` et `/auth/reset-password`.
  - Ajout de `AppEnv.useRemoteApi` (`SPORTXP_USE_REMOTE_API` ou `SPORTXP_API_URL`) permettant d'utiliser les services locaux persistés par défaut en développement ou l'API REST distante lorsque configurée.
- **Stockage (`lib/core/storage/user_storage.dart`)** : création de `UserStorage` et `KeyValueUserStorage` pour persister le profil actif et l'identifiant utilisateur courant.
- **Services (`lib/core/services/`)** :
  - Mise à jour de `AuthService` / `RemoteAuthService` (inscription avec prénom/nom, mot de passe oublié).
  - Création de `LocalAuthService` (comptes locaux persistés dans `KeyValueStorage`, détection d'email dupliqué, vérification d'identifiants, gestion de session).
  - Mise à jour de `UserService` / `RemoteUserService` (mise à jour complète du profil).
  - Création de `LocalUserService` (lecture/mise à jour du profil actif et synchronisation avec les comptes locaux).
- **Repositories (`lib/core/repositories/`)** :
  - Mise à jour de `AuthRepository` / `AuthRepositoryImpl` (synchronisation `TokenStorage` + `UserStorage`, déconnexion complète, réinitialisation de mot de passe).
  - Mise à jour de `UserRepository` / `UserRepositoryImpl` (cache local `UserStorage` et repli hors-ligne sécurisé).
- **Providers (`lib/core/providers/`)** :
  - Création de `userProfileProvider` (`UserProfileNotifier` exposant `AsyncValue<UserProfile?>`).
  - Enrichissement de `authStateProvider` (`AuthStateNotifier` : restauration de session au démarrage, `signIn`, `register`, `requestPasswordReset`, `signOut`).
  - Câblage dans `core_providers.dart` et `repository_providers.dart`.
- **Navigation (`lib/core/navigation/app_routes.dart`, `lib/core/navigation/app_router.dart`)** :
  - Activation de la protection des routes (`GoRouter` avec `refreshListenable` réactif sur `authStateProvider` et `onboardingCompleted`).

### Couche `features/`
- **Authentification (`lib/features/auth/presentation/`)** :
  - `screens/splash_screen.dart` : écran de démarrage pendant l'initialisation de session.
  - `screens/welcome_screen.dart` : écran d'accueil présentant SportXP avec accès Connexion / Inscription.
  - `screens/login_screen.dart` : connexion avec validation et lien mot de passe oublié.
  - `screens/register_screen.dart` : inscription (prénom, nom, email, mot de passe, confirmation).
  - `screens/forgot_password_screen.dart` : demande de réinitialisation de mot de passe et écran de confirmation.
  - `widgets/auth_feedback_banner.dart` : bannière d'affichage des erreurs `AppFailure` et retours.
- **Onboarding (`lib/features/onboarding/presentation/screens/onboarding_screen.dart`)** :
  - Parcours en 4 étapes : Présentation, Sports pratiqués (Course à pied, Musculation, Natation, Cyclisme, Mobilité & Yoga, Autres + sports personnalisés), Objectifs sportifs + cible hebdomadaire, Niveau sportif initial.
- **Profil utilisateur (`lib/features/profile/presentation/`)** :
  - `screens/profile_screen.dart` : affichage complet (photo/avatar, nom & prénom, email, niveau sportif, sports favoris, objectifs personnels, apparence, déconnexion avec confirmation).
  - `screens/edit_profile_screen.dart` : modification complète du profil et sélection d'avatar (avatars prédéfinis, URL personnalisée ou initiales).
  - `widgets/profile_avatar.dart`, `widgets/sport_selection_section.dart`, `widgets/goal_selection_section.dart`, `widgets/sport_level_selector.dart` : composants modulaires réutilisés entre l'onboarding et l'édition de profil.
- **Tableau de bord (`lib/features/dashboard/presentation/screens/dashboard_screen.dart`)** :
  - Personnalisation légère avec accueil par prénom, badge de niveau et sports suivis.

---

## 2. Modèles créés et étendus

| Modèle / Enum | Fichier | Rôle |
| --- | --- | --- |
| `SportLevel` (+ `SportLevelX`) | `lib/core/models/user_profile.dart` | Niveau sportif (`beginner`, `intermediate`, `advanced`, `expert`), recommandations hebdomadaires et `xpCalibrationFactor`. |
| `SportGoalType` (+ `SportGoalTypeX`) | `lib/core/models/user_profile.dart` | Objectifs personnels (`regularity`, `endurance`, `strength`, `wellness`, `performance`, `recovery`). |
| `XpProfileCalibration` | `lib/core/models/user_profile.dart` | Contrat préparé pour le futur moteur XP (niveau initial, cible hebdomadaire, jours de repos, facteur de calibration). |
| `UserProfile` (étendu) | `lib/core/models/user_profile.dart` | Ajout de `firstName`, `lastName`, `customSports`, `goals`, `personalGoalNote`, `sportLevel`, `onboardingCompleted`, `updatedAt`, getters `fullName`, `initials`, `xpCalibration`. |
| `AvatarPreset` | `lib/features/profile/presentation/widgets/profile_avatar.dart` | Descripteur d'avatars sportifs prédéfinis (`preset:<id>`). |
| `BuiltInSports.other` | `lib/core/sports/built_in_sports.dart` | Catégorie « Autres sports » intégrée au `SportRegistry`. |

---

## 3. Routes ajoutées

| Nom (`AppRoutes`) | Chemin (`path`) | Écran | Garde d'accès |
| --- | --- | --- | --- |
| `splashName` | `/splash` | `SplashScreen` | Affiché tant que `AuthSessionStatus == initializing`. |
| `welcomeName` | `/welcome` | `WelcomeScreen` | Public (non authentifié). |
| `loginName` | `/login` | `LoginScreen` | Public (non authentifié). |
| `registerName` | `/register` | `RegisterScreen` | Public (non authentifié). |
| `forgotPasswordName` | `/forgot-password` | `ForgotPasswordScreen` | Public (non authentifié). |
| `onboardingName` | `/onboarding` | `OnboardingScreen` | Authentifié avec `onboardingCompleted == false`. |
| `dashboardName` | `/` | `DashboardScreen` | Authentifié + onboarding terminé. |
| `activitiesName` | `/activities` | `ActivitiesScreen` | Authentifié + onboarding terminé. |
| `progressionName` | `/progression` | `ProgressionScreen` | Authentifié + onboarding terminé. |
| `profileName` | `/profile` | `ProfileScreen` | Authentifié + onboarding terminé. |
| `editProfileName` | `/profile/edit` | `EditProfileScreen` | Authentifié + onboarding terminé (`_rootNavigatorKey`). |

---

## 4. Instructions de test

### Vérifications automatisées
```bash
flutter analyze
flutter test
```

Couverture actuelle des tests :
- `test/core/form_validators_test.dart` : validation prénom/nom, email, mot de passe, confirmation, URL/preset d'avatar.
- `test/core/auth_and_user_persistence_test.dart` : sérialisation `UserProfile` + `XpProfileCalibration`, inscription, détection de doublon email, persistance de session, mise à jour de profil, déconnexion, reconnexion, mot de passe oublié.
- `test/core/error_and_models_test.dart` & `test/core/sport_registry_test.dart` : modèles Phase 1, `ErrorMapper`, `Result`, `SportRegistry`.
- `test/widget_test.dart` : transition Splash -> Welcome -> Login -> Forgot Password ; restauration d'une session authentifiée -> Dashboard -> onglets -> déconnexion avec confirmation ; `AsyncValueWidget`.
- `test/features/auth_onboarding_profile_flow_test.dart` : parcours complet Inscription (avec validation) -> Onboarding (4 étapes) -> Dashboard -> Profil -> Édition du profil.

### Tests manuels recommandés (`flutter run`)
1. **Inscription & Onboarding** : lancer l'app -> *Créer un compte* -> tester les erreurs de validation -> créer un compte -> parcourir les 4 étapes d'onboarding (tester aussi *Autres sports* + ajout personnalisé) -> vérifier l'arrivée sur le Dashboard avec vos sports.
2. **Persistance de session** : fermer complètement l'application puis la relancer -> vérifier que l'écran Splash restaure directement la session sur le Dashboard (sans repasser par Welcome ni Onboarding).
3. **Modification du profil** : ouvrir l'onglet *Profil* -> *Modifier mes informations* -> changer l'avatar (preset ou URL), le nom, l'email, les sports, les objectifs ou le niveau -> enregistrer et vérifier la mise à jour immédiate.
4. **Déconnexion & Reconnexion** : dans *Profil*, cliquer sur *Se déconnecter*, confirmer -> vérifier le retour sur *Welcome* -> se reconnecter avec un mauvais mot de passe (message d'erreur) puis avec le bon mot de passe (retour direct sur le Dashboard avec le profil restauré).
5. **Mot de passe oublié** : depuis *Connexion*, cliquer sur *Mot de passe oublié ?* -> saisir un email valide -> vérifier l'écran de confirmation.
6. **Mode API distante (optionnel)** : lancer avec `--dart-define=SPORTXP_USE_REMOTE_API=true --dart-define=SPORTXP_API_URL=https://votre-api/v1`.
