import 'dart:convert';

import 'package:sport_xp/core/models/activity_session.dart';
import 'package:sport_xp/core/storage/key_value_storage.dart';

/// Contrat de persistance locale des séances sportives par utilisateur.
abstract interface class ActivityStorage {
  Future<List<ActivitySession>> readActivities(String userId);
  Future<void> saveActivities(String userId, List<ActivitySession> sessions);
  Future<void> clearActivities(String userId);
}

/// Implémentation de [ActivityStorage] adossée à [KeyValueStorage].
class KeyValueActivityStorage implements ActivityStorage {
  KeyValueActivityStorage(this._storage);

  static const String _keyPrefix = 'sportxp_activities_';

  final KeyValueStorage _storage;

  String _keyFor(String userId) => '$_keyPrefix$userId';

  @override
  Future<List<ActivitySession>> readActivities(String userId) async {
    final raw = await _storage.getString(_keyFor(userId));
    if (raw == null || raw.isEmpty) {
      return const <ActivitySession>[];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List<dynamic>) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(ActivitySession.fromJson)
            .toList(growable: false);
      }
    } catch (_) {
      return const <ActivitySession>[];
    }
    return const <ActivitySession>[];
  }

  @override
  Future<void> saveActivities(
    String userId,
    List<ActivitySession> sessions,
  ) async {
    final encoded = jsonEncode(
      sessions.map((session) => session.toJson()).toList(growable: false),
    );
    await _storage.setString(_keyFor(userId), encoded);
  }

  @override
  Future<void> clearActivities(String userId) async {
    await _storage.remove(_keyFor(userId));
  }
}
