import 'package:equatable/equatable.dart';

/// Enveloppe générique pour les réponses paginées provenant du backend.
class PaginatedResponse<T> extends Equatable {
  const PaginatedResponse({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.hasMore,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> itemJson) itemFromJson,
  ) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(itemFromJson)
        .toList();

    return PaginatedResponse<T>(
      items: items,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? items.length,
      totalCount: (json['totalCount'] as num?)?.toInt() ?? items.length,
      hasMore: json['hasMore'] as bool? ?? false,
    );
  }

  final List<T> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final bool hasMore;

  @override
  List<Object?> get props => <Object?>[items, page, pageSize, totalCount, hasMore];
}
