import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/error/error_mapper.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/models/xp_progression.dart';

void main() {
  group('Result & ErrorMapper', () {
    test('Result.fold and map handle success and failure cleanly', () {
      const success = Result<int>.success(10);
      final doubled = success.map((value) => value * 2);
      expect(doubled.dataOrNull, equals(20));

      const failure = Result<int>.failure(NetworkFailure());
      final folded = failure.fold(
        onSuccess: (_) => 'ok',
        onFailure: (f) => f.code ?? 'err',
      );
      expect(folded, equals('NETWORK_ERROR'));
    });

    test('ErrorMapper maps HTTP status codes and timeouts accurately', () {
      final requestOptions = RequestOptions(path: '/activities');

      final unauthorized = ErrorMapper.map(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: requestOptions,
            statusCode: 401,
          ),
        ),
      );
      expect(unauthorized, isA<UnauthorizedFailure>());

      final validation = ErrorMapper.map(
        DioException(
          requestOptions: requestOptions,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: requestOptions,
            statusCode: 422,
            data: <String, dynamic>{
              'message': 'Durée invalide',
              'errors': <String, dynamic>{
                'duration': <String>['Doit être positive'],
              },
            },
          ),
        ),
      );
      expect(validation, isA<ValidationFailure>());
      expect(
        (validation as ValidationFailure).fieldErrors['duration'],
        equals('Doit être positive'),
      );

      final timeout = ErrorMapper.map(TimeoutException('timeout'));
      expect(timeout, isA<NetworkFailure>());
      expect((timeout as NetworkFailure).isTimeout, isTrue);
    });
  });

  group('Core models JSON serialization', () {
    test('ActivitySession serializes generic multi-sport metrics', () {
      final session = ActivitySession(
        id: 'act-1',
        userId: 'usr-1',
        sportId: 'running',
        startedAt: DateTime.utc(2026, 12, 1, 8, 30),
        duration: const Duration(minutes: 40),
        effort: PerceivedEffort.moderate,
        metrics: const <String, double>{'distance_km': 6.5},
        xpEarned: 88,
      );

      final roundTrip = ActivitySession.fromJson(session.toJson());
      expect(roundTrip, equals(session));
    });

    test('UserProfile and UserProgression serialize cleanly', () {
      final profile = UserProfile(
        id: 'usr-1',
        displayName: 'Alex',
        email: 'alex@sportxp.app',
        preferredSportIds: const <String>['running', 'mobility'],
        createdAt: DateTime.utc(2026, 12, 5),
      );

      expect(UserProfile.fromJson(profile.toJson()), equals(profile));

      const progression = UserProgression(
        totalXp: 150,
        levelInfo: LevelInfo(
          level: 2,
          title: 'Régulier',
          currentLevelMinXp: 100,
          nextLevelMinXp: 200,
        ),
        xpBySport: <String, int>{'running': 100, 'mobility': 50},
      );

      final roundTrip = UserProgression.fromJson(progression.toJson());
      expect(roundTrip, equals(progression));
      expect(roundTrip.levelProgress, closeTo(0.5, 0.001));
    });
  });
}
