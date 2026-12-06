/// Utilitaires de validation de structure JSON lors du décodage API.
abstract final class JsonHelpers {
  /// Garantit que [data] est un objet JSON `Map<String, dynamic>`.
  static Map<String, dynamic> asMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    throw const FormatException('Objet JSON attendu dans la réponse API.');
  }

  /// Garantit que [data] est une liste d'objets JSON.
  static List<Map<String, dynamic>> asMapList(dynamic data) {
    if (data is List<dynamic>) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    throw const FormatException('Liste JSON attendue dans la réponse API.');
  }
}
