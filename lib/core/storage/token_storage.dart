import 'dart:convert';

import 'package:sport_xp/core/models/auth_session.dart';
import 'package:sport_xp/core/storage/key_value_storage.dart';

/// Contrat de persistance des jetons d'authentification.
///
/// Peut être remplacé en phase ultérieure par un stockage chiffré natif
/// (ex: Keychain / Keystore) sans modifier les intercepteurs réseau.
abstract interface class TokenStorage {
  Future<AuthTokens?> readTokens();
  Future<void> saveTokens(AuthTokens tokens);
  Future<void> clearTokens();
}

/// Implémentation de [TokenStorage] adossée à [KeyValueStorage].
class KeyValueTokenStorage implements TokenStorage {
  KeyValueTokenStorage(this._storage);

  static const String _tokensKey = 'sportxp_auth_tokens';

  final KeyValueStorage _storage;

  @override
  Future<AuthTokens?> readTokens() async {
    final raw = await _storage.getString(_tokensKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AuthTokens.fromJson(decoded);
      }
    } catch (_) {
      await clearTokens();
    }
    return null;
  }

  @override
  Future<void> saveTokens(AuthTokens tokens) async {
    final encoded = jsonEncode(tokens.toJson());
    await _storage.setString(_tokensKey, encoded);
  }

  @override
  Future<void> clearTokens() async {
    await _storage.remove(_tokensKey);
  }
}
