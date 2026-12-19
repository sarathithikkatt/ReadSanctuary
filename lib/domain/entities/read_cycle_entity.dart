/// Pure Dart domain entity representing a single read-through or reread cycle for a book.
class ReadCycleEntity {
  final String id;
  final String bookId;
  final int cycleNumber;
  final int? startedAt; // Unix epoch ms
  final int? finishedAt; // Unix epoch ms
  final double? rating;
  final String? notes;
  final int createdAt; // Unix epoch ms

  const ReadCycleEntity({
    required this.id,
    required this.bookId,
    this.cycleNumber = 1,
    this.startedAt,
    this.finishedAt,
    this.rating,
    this.notes,
    required this.createdAt,
  });

  ReadCycleEntity copyWith({
    String? id,
    String? bookId,
    int? cycleNumber,
    int? startedAt,
    int? finishedAt,
    double? rating,
    String? notes,
    int? createdAt,
  }) {
    return ReadCycleEntity(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      cycleNumber: cycleNumber ?? this.cycleNumber,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReadCycleEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          cycleNumber == other.cycleNumber &&
          finishedAt == other.finishedAt;

  @override
  int get hashCode => id.hashCode ^ cycleNumber.hashCode ^ finishedAt.hashCode;
}
