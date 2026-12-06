import 'dart:convert';

import 'package:sport_xp/core/error/app_failure.dart';
import 'package:sport_xp/core/error/result.dart';
import 'package:sport_xp/core/models/auth_session.dart';
import 'package:sport_xp/core/models/user_profile.dart';
import 'package:sport_xp/core/services/auth_service.dart';
import 'package:sport_xp/core/storage/key_value_storage.dart';
import 'package:sport_xp/core/storage/user_storage.dart';

/// Implémentation locale et persistante de [AuthService] pour le mode
/// hors-ligne / développement sans serveur backend dédié.
class LocalAuthService implements AuthService {
  LocalAuthService(
    this._storage,
    this._userStorage, {
    this.simulatedDelay = const Duration(milliseconds: 250),
  });

  static const String accountsStorageKey = 'sportxp_local_accounts';

  final KeyValueStorage _storage;
  final UserStorage _userStorage;
  final Duration simulatedDelay;

  @override
  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    try {
      final normalizedEmail = email.trim().toLowerCase();
      final accounts = await _readAccounts();
      final account = accounts[normalizedEmail];

      if (account == null || account.passwordDigest != _digest(password)) {
        return const Result<AuthSession>.failure(
          UnauthorizedFailure(
            message: 'Adresse email ou mot de passe incorrect.',
            code: 'INVALID_CREDENTIALS',
          ),
        );
      }

      await _userStorage.saveActiveUserId(account.profile.id);
      await _userStorage.saveActiveProfile(account.profile);

      return Result<AuthSession>.success(
        AuthSession(
          userId: account.profile.id,
          tokens: _issueTokens(account.profile.id),
        ),
      );
    } catch (error, stackTrace) {
      return Result<AuthSession>.failure(
        CacheFailure(
          message: 'Impossible de vérifier vos identifiants localement.',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Result<AuthSession>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    try {
      final cleanFirstName = firstName.trim();
      final cleanLastName = lastName.trim();
      final cleanEmail = email.trim();
      final normalizedEmail = cleanEmail.toLowerCase();

      final accounts = await _readAccounts();
      if (accounts.containsKey(normalizedEmail)) {
        return const Result<AuthSession>.failure(
          ValidationFailure(
            message: 'Un compte SportXP existe déjà avec cette adresse email.',
            code: 'EMAIL_ALREADY_EXISTS',
            fieldErrors: <String, String>{
              'email': 'Cette adresse email est déjà utilisée.',
            },
          ),
        );
      }

      final now = DateTime.now().toUtc();
      final userId = 'usr_${now.microsecondsSinceEpoch}';
      final profile = UserProfile(
        id: userId,
        firstName: cleanFirstName,
        lastName: cleanLastName,
        displayName: '$cleanFirstName $cleanLastName'.trim(),
        email: cleanEmail,
        createdAt: now,
        updatedAt: now,
      );

      accounts[normalizedEmail] = _LocalAccountRecord(
        passwordDigest: _digest(password),
        profile: profile,
      );

      await _writeAccounts(accounts);
      await _userStorage.saveActiveUserId(userId);
      await _userStorage.saveActiveProfile(profile);

      return Result<AuthSession>.success(
        AuthSession(
          userId: userId,
          tokens: _issueTokens(userId),
        ),
      );
    } catch (error, stackTrace) {
      return Result<AuthSession>.failure(
        CacheFailure(
          message: 'Impossible d’enregistrer le compte localement.',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Result<void>> requestPasswordReset({
    required String email,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) {
      return const Result<void>.failure(
        ValidationFailure(
          message: 'Veuillez renseigner une adresse email valide.',
          fieldErrors: <String, String>{
            'email': 'L’adresse email est obligatoire.',
          },
        ),
      );
    }

    return const Result<void>.success(null);
  }

  @override
  Future<Result<AuthTokens>> refreshTokens(String refreshToken) async {
    final userId = await _userStorage.readActiveUserId();
    if (userId == null || userId.isEmpty || refreshToken.isEmpty) {
      return const Result<AuthTokens>.failure(UnauthorizedFailure());
    }
    return Result<AuthTokens>.success(_issueTokens(userId));
  }

  @override
  Future<Result<void>> signOut() async {
    await _userStorage.clearActiveUserId();
    await _userStorage.clearActiveProfile();
    return const Result<void>.success(null);
  }

  /// Synchronise les modifications d'un profil dans la table des comptes locaux
  /// afin que les reconnexions conservent les préférences, sports et objectifs.
  Future<void> syncAccountProfile(
    UserProfile updatedProfile, {
    String? previousEmail,
  }) async {
    final accounts = await _readAccounts();
    final oldKey = previousEmail?.trim().toLowerCase();
    final newKey = updatedProfile.email.trim().toLowerCase();

    _LocalAccountRecord? existing;
    if (oldKey != null && accounts.containsKey(oldKey)) {
      existing = accounts.remove(oldKey);
    } else {
      for (final entry in accounts.entries) {
        if (entry.value.profile.id == updatedProfile.id) {
          existing = accounts.remove(entry.key);
          break;
        }
      }
    }

    if (existing != null) {
      accounts[newKey] = _LocalAccountRecord(
        passwordDigest: existing.passwordDigest,
        profile: updatedProfile,
      );
      await _writeAccounts(accounts);
    }
  }

  /// Vérifie si un email appartient déjà à un autre compte local.
  Future<bool> isEmailTakenByOtherUser(String email, String currentUserId) async {
    final accounts = await _readAccounts();
    final record = accounts[email.trim().toLowerCase()];
    return record != null && record.profile.id != currentUserId;
  }

  AuthTokens _issueTokens(String userId) {
    final now = DateTime.now().toUtc();
    return AuthTokens(
      accessToken: 'local_access_${userId}_${now.millisecondsSinceEpoch}',
      refreshToken: 'local_refresh_${userId}_${now.millisecondsSinceEpoch}',
      expiresAt: now.add(const Duration(days: 7)),
    );
  }

  Future<Map<String, _LocalAccountRecord>> _readAccounts() async {
    final raw = await _storage.getString(accountsStorageKey);
    if (raw == null || raw.isEmpty) {
      return <String, _LocalAccountRecord>{};
    }

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return <String, _LocalAccountRecord>{};
    }

    final result = <String, _LocalAccountRecord>{};
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is Map<String, dynamic>) {
        result[entry.key] = _LocalAccountRecord.fromJson(value);
      }
    }
    return result;
  }

  Future<void> _writeAccounts(
    Map<String, _LocalAccountRecord> accounts,
  ) async {
    final payload = accounts.map(
      (key, value) => MapEntry<String, dynamic>(key, value.toJson()),
    );
    await _storage.setString(accountsStorageKey, jsonEncode(payload));
  }

  static String _digest(String input) {
    // Empreinte déterministe sans dépendance externe pour le stockage local de dev.
    const int fnvPrime = 0x01000193;
    int hash = 0x811c9dc5;
    for (final byte in utf8.encode('sportxp::$input')) {
      hash ^= byte;
      hash = (hash * fnvPrime) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}

class _LocalAccountRecord {
  const _LocalAccountRecord({
    required this.passwordDigest,
    required this.profile,
  });

  factory _LocalAccountRecord.fromJson(Map<String, dynamic> json) {
    return _LocalAccountRecord(
      passwordDigest: json['passwordDigest'] as String? ?? '',
      profile: UserProfile.fromJson(
        json['profile'] as Map<String, dynamic>? ?? const <String, dynamic>{},
      ),
    );
  }

  final String passwordDigest;
  final UserProfile profile;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'passwordDigest': passwordDigest,
      'profile': profile.toJson(),
    };
  }
}
