import 'dart:convert';

import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/storage/key_value_storage.dart';

/// Contrat de persistance locale du profil et de l'identifiant utilisateur actif.
abstract interface class UserStorage {
  Future<UserProfile?> readActiveProfile();
  Future<void> saveActiveProfile(UserProfile profile);
  Future<void> clearActiveProfile();

  Future<String?> readActiveUserId();
  Future<void> saveActiveUserId(String userId);
  Future<void> clearActiveUserId();
}

/// Implémentation de [UserStorage] adossée à [KeyValueStorage].
class KeyValueUserStorage implements UserStorage {
  KeyValueUserStorage(this._storage);

  static const String activeProfileKey = 'sportxp_active_profile';
  static const String activeUserIdKey = 'sportxp_active_user_id';

  final KeyValueStorage _storage;

  @override
  Future<UserProfile?> readActiveProfile() async {
    final raw = await _storage.getString(activeProfileKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserProfile.fromJson(decoded);
      }
    } catch (_) {
      await clearActiveProfile();
    }
    return null;
  }

  @override
  Future<void> saveActiveProfile(UserProfile profile) async {
    final encoded = jsonEncode(profile.toJson());
    await _storage.setString(activeProfileKey, encoded);
  }

  @override
  Future<void> clearActiveProfile() async {
    await _storage.remove(activeProfileKey);
  }

  @override
  Future<String?> readActiveUserId() => _storage.getString(activeUserIdKey);

  @override
  Future<void> saveActiveUserId(String userId) =>
      _storage.setString(activeUserIdKey, userId);

  @override
  Future<void> clearActiveUserId() => _storage.remove(activeUserIdKey);
}
