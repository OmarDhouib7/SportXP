/// Validateurs réutilisables pour les formulaires d'authentification et de profil.
abstract final class FormValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _hasLetterRegex = RegExp(r'[A-Za-zÀ-ÖØ-öø-ÿ]');
  static final RegExp _hasDigitRegex = RegExp(r'\d');

  /// Valide un nom ou prénom.
  static String? name(
    String? value, {
    String fieldLabel = 'Ce champ',
    int minLength = 2,
    int maxLength = 50,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return '$fieldLabel est obligatoire.';
    }
    if (trimmed.length < minLength) {
      return '$fieldLabel doit contenir au moins $minLength caractères.';
    }
    if (trimmed.length > maxLength) {
      return '$fieldLabel ne peut pas dépasser $maxLength caractères.';
    }
    return null;
  }

  /// Valide une adresse email.
  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'L’adresse email est obligatoire.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Veuillez saisir une adresse email valide.';
    }
    return null;
  }

  /// Valide un mot de passe à la connexion (vérifie simplement qu'il n'est pas vide).
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est obligatoire.';
    }
    return null;
  }

  /// Valide un nouveau mot de passe lors de l'inscription.
  static String? newPassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Le mot de passe est obligatoire.';
    }
    if (raw.length < 8) {
      return 'Le mot de passe doit contenir au moins 8 caractères.';
    }
    if (!_hasLetterRegex.hasMatch(raw) || !_hasDigitRegex.hasMatch(raw)) {
      return 'Incluez au moins une lettre et un chiffre.';
    }
    return null;
  }

  /// Valide la confirmation de mot de passe.
  static String? confirmPassword(String? value, String originalPassword) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Veuillez confirmer votre mot de passe.';
    }
    if (raw != originalPassword) {
      return 'Les mots de passe ne correspondent pas.';
    }
    return null;
  }

  /// Valide une URL optionnelle de photo de profil.
  static String? optionalImageUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.startsWith('preset:')) {
      return null;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return 'Entrez une URL valide commençant par http:// ou https://.';
    }
    return null;
  }
}
