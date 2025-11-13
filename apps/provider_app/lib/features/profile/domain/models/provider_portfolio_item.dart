import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a single portfolio/work-sample entry for a provider profile.
class ProviderPortfolioItem {
  const ProviderPortfolioItem({
    this.url,
    this.storagePath,
    this.description,
    this.createdAt,
  });

  /// Directly usable HTTPS image URL. May be null when the sample lives in Storage.
  final String? url;

  /// Cloud Storage path or gs:// reference that requires resolution to a download URL.
  final String? storagePath;

  /// Optional caption/description supplied with the work sample.
  final String? description;

  /// Timestamp to retain ordering metadata when provided.
  final DateTime? createdAt;

  /// Indicates whether the sample already exposes an https endpoint.
  bool get hasDirectUrl => url != null && url!.startsWith('http');

  /// Returns true when we must resolve the asset via Firebase Storage.
  bool get requiresStorageResolution =>
      !hasDirectUrl && (storagePath != null && storagePath!.isNotEmpty);

  /// Cache key useful for memoising download URLs.
  String get cacheKey => storagePath ?? url ?? description ?? '';

  ProviderPortfolioItem copyWith({
    String? url,
    String? storagePath,
    String? description,
    DateTime? createdAt,
  }) {
    return ProviderPortfolioItem(
      url: url ?? this.url,
      storagePath: storagePath ?? this.storagePath,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toCacheJson() {
    return <String, dynamic>{
      'url': url,
      'storagePath': storagePath,
      'description': description,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return <String, dynamic>{
      if (hasDirectUrl) 'imageUrl': url,
      if (!hasDirectUrl && storagePath != null) 'storagePath': storagePath,
      if (description != null) 'description': description,
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    };
  }

  static ProviderPortfolioItem fromCacheJson(Map<String, dynamic> json) {
    final String? url = json['url'] as String?;
    final String? storagePath = json['storagePath'] as String?;
    final String? description = json['description'] as String?;
    final DateTime? createdAt = _parseDate(json['createdAt']);
    return ProviderPortfolioItem(
      url: url,
      storagePath: storagePath,
      description: description,
      createdAt: createdAt,
    );
  }

  static ProviderPortfolioItem fromFirestoreMap(Map<String, dynamic> map) {
    final dynamic rawUrl = map['imageUrl'] ?? map['url'] ?? map['preview'] ?? map['path'];
    final String? description = map['description'] as String? ?? map['caption'] as String?;
    final DateTime? createdAt = _parseDate(map['createdAt']);

    if (rawUrl is String && rawUrl.startsWith('http')) {
      return ProviderPortfolioItem(
        url: rawUrl,
        description: description,
        createdAt: createdAt,
      );
    }

    if (rawUrl is String && rawUrl.isNotEmpty) {
      return ProviderPortfolioItem(
        storagePath: rawUrl,
        description: description,
        createdAt: createdAt,
      );
    }

    final String? storagePath = map['storagePath'] as String? ?? map['filePath'] as String?;
    return ProviderPortfolioItem(
      url: storagePath == null ? rawUrl as String? : null,
      storagePath: storagePath,
      description: description,
      createdAt: createdAt,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return null;
  }
}
