/// Pure Dart domain entity representing a user-defined custom reading challenge.
/// Free from any Flutter, Riverpod, or Drift dependencies.
class ReadingChallengeEntity {
  final String id;
  final String title;
  final String? description;

  /// Target measurement unit: 'books', 'pages', or 'minutes'.
  final String metricType;
  final int targetValue;

  /// Challenge window boundaries in Unix epoch milliseconds.
  final int startDateMs;
  final int endDateMs;

  /// Optional format constraint (e.g. 'audiobook', 'ebook', 'paperback', 'hardcover').
  final String? filterFormat;

  /// Optional shelf constraint.
  final String? filterShelfId;

  final int createdAt;
  final int updatedAt;
  final int? deletedAt;

  const ReadingChallengeEntity({
    required this.id,
    required this.title,
    this.description,
    this.metricType = 'books',
    required this.targetValue,
    required this.startDateMs,
    required this.endDateMs,
    this.filterFormat,
    this.filterShelfId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  bool get isDeleted => deletedAt != null;

  ReadingChallengeEntity copyWith({
    String? id,
    String? title,
    String? Function()? description,
    String? metricType,
    int? targetValue,
    int? startDateMs,
    int? endDateMs,
    String? Function()? filterFormat,
    String? Function()? filterShelfId,
    int? createdAt,
    int? updatedAt,
    int? Function()? deletedAt,
  }) {
    return ReadingChallengeEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description != null ? description() : this.description,
      metricType: metricType ?? this.metricType,
      targetValue: targetValue ?? this.targetValue,
      startDateMs: startDateMs ?? this.startDateMs,
      endDateMs: endDateMs ?? this.endDateMs,
      filterFormat: filterFormat != null ? filterFormat() : this.filterFormat,
      filterShelfId:
          filterShelfId != null ? filterShelfId() : this.filterShelfId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt != null ? deletedAt() : this.deletedAt,
    );
  }
}
