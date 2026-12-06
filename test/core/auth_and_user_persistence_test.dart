import 'package:flutter_test/flutter_test.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/auth_session.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/repositories/auth_repository.dart';
import 'package:sport_xp/core/repositories/user_repository.dart';
import 'package:sport_xp/core/services/local_auth_service.dart';
import 'package:sport_xp/core/services/local_user_service.dart';
import 'package:sport_xp/core/storage/key_value_storage.dart';
import 'package:sport_xp/core/storage/token_storage.dart';
import 'package:sport_xp/core/storage/user_storage.dart';

void main() {
  group('UserProfile extended model & XP calibration', () {
    test('serializes Phase 2 profile fields and exposes XP calibration', () {
      final profile = UserProfile(
        id: 'usr-42',
        firstName: 'Camille',
        lastName: 'Durand',
        displayName: 'Camille Durand',
        email: 'camille@sportxp.app',
        avatarUrl: 'preset:runner',
        preferredSportIds: const <String>['running', 'strength'],
        customSports: const <String>['Escalade'],
        goals: const <SportGoalType>[
          SportGoalType.regularity,
          SportGoalType.endurance,
        ],
        personalGoalNote: 'Finir un semi-marathon',
        sportLevel: SportLevel.intermediate,
        onboardingCompleted: true,
        preferences: const UserPreferences(
          weeklySessionTarget: 4,
        ),
        createdAt: DateTime.utc(2026, 12, 6),
        updatedAt: DateTime.utc(2026, 12, 6, 12),
      );

      final roundTrip = UserProfile.fromJson(profile.toJson());
      expect(roundTrip, equals(profile));
      expect(roundTrip.fullName, equals('Camille Durand'));
      expect(roundTrip.initials, equals('CD'));
      expect(roundTrip.xpCalibration.trackedSportCount, equals(3));
      expect(
        roundTrip.xpCalibration.calibrationFactor,
        equals(SportLevel.intermediate.xpCalibrationFactor),
      );
    });
  });

  group('Local auth, session persistence, and user repository', () {
    late InMemoryKeyValueStorage kvStorage;
    late TokenStorage tokenStorage;
    late UserStorage userStorage;
    late LocalAuthService authService;
    late LocalUserService userService;
    late AuthRepository authRepository;
    late UserRepository userRepository;

    setUp(() {
      kvStorage = InMemoryKeyValueStorage();
      tokenStorage = KeyValueTokenStorage(kvStorage);
      userStorage = KeyValueUserStorage(kvStorage);
      authService = LocalAuthService(
        kvStorage,
        userStorage,
        simulatedDelay: Duration.zero,
      );
      userService = LocalUserService(
        userStorage,
        localAuthService: authService,
        simulatedDelay: Duration.zero,
      );
      authRepository = AuthRepositoryImpl(
        authService,
        tokenStorage,
        userStorage,
      );
      userRepository = UserRepositoryImpl(userService, userStorage);
    });

    test('registers, persists session, updates profile, signs out, and signs back in', () async {
      final registerResult = await authRepository.register(
        firstName: 'Alex',
        lastName: 'Martin',
        email: 'alex@sportxp.app',
        password: 'Password1',
      );

      expect(registerResult, isA<Success<AuthSession>>());
      expect(await authRepository.getStoredTokens(), isNotNull);

      final initialProfile = await userRepository.getCurrentUser();
      expect(initialProfile.dataOrNull?.onboardingCompleted, isFalse);
      expect(initialProfile.dataOrNull?.fullName, equals('Alex Martin'));

      // Duplicate email fails with ValidationFailure.
      final duplicateResult = await authRepository.register(
        firstName: 'Alex',
        lastName: 'Bis',
        email: 'ALEX@sportxp.app',
        password: 'Password1',
      );
      expect(duplicateResult.failureOrNull, isA<ValidationFailure>());

      // Update onboarding & profile details.
      final updatedResult = await userRepository.updateProfile(
        preferredSportIds: const <String>['running', 'cycling'],
        customSports: const <String>['Padel'],
        goals: const <SportGoalType>[SportGoalType.regularity],
        sportLevel: SportLevel.advanced,
        onboardingCompleted: true,
      );
      expect(updatedResult.dataOrNull?.onboardingCompleted, isTrue);
      expect(updatedResult.dataOrNull?.sportLevel, equals(SportLevel.advanced));

      // Sign out clears tokens & active profile.
      await authRepository.signOut();
      expect(await authRepository.getStoredTokens(), isNull);
      expect(await userRepository.getCachedUser(), isNull);

      // Wrong password fails.
      final badLogin = await authRepository.signIn(
        email: 'alex@sportxp.app',
        password: 'WrongPassword1',
      );
      expect(badLogin.failureOrNull, isA<UnauthorizedFailure>());

      // Valid sign in restores persisted profile & onboarding state.
      final goodLogin = await authRepository.signIn(
        email: 'alex@sportxp.app',
        password: 'Password1',
      );
      expect(goodLogin, isA<Success<AuthSession>>());

      final restoredProfile = await userRepository.getCurrentUser();
      expect(restoredProfile.dataOrNull?.onboardingCompleted, isTrue);
      expect(
        restoredProfile.dataOrNull?.preferredSportIds,
        equals(const <String>['running', 'cycling']),
      );
      expect(
        restoredProfile.dataOrNull?.customSports,
        equals(const <String>['Padel']),
      );
    });

    test('handles password reset request validation', () async {
      final invalid = await authRepository.requestPasswordReset(email: '   ');
      expect(invalid.failureOrNull, isA<ValidationFailure>());

      final valid = await authRepository.requestPasswordReset(
        email: 'alex@sportxp.app',
      );
      expect(valid, isA<Success<void>>());
    });
  });
}
