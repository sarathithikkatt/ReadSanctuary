/// Pure Dart domain entity representing a note, quote, or highlight attached to a book.
class BookNoteEntity {
  final String id;
  final String bookId;
  final String noteType; // 'quote', 'thought', 'character', 'bookmark'
  final String content; // Text or OCR-scanned quote
  final int? pageNumber;
  final int? paragraphIndex; // 0-based EPUB paragraph index (Schema v8)
  final String? highlightColor; // 'amber', 'mint', or null (Schema v8)
  final String?
      annotation; // Optional user note attached to quote/highlight (Schema v8)
  final int createdAt; // Unix epoch ms

  const BookNoteEntity({
    required this.id,
    required this.bookId,
    this.noteType = 'thought',
    required this.content,
    this.pageNumber,
    this.paragraphIndex,
    this.highlightColor,
    this.annotation,
    required this.createdAt,
  });

  BookNoteEntity copyWith({
    String? id,
    String? bookId,
    String? noteType,
    String? content,
    int? pageNumber,
    int? paragraphIndex,
    String? highlightColor,
    String? annotation,
    int? createdAt,
  }) {
    return BookNoteEntity(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      noteType: noteType ?? this.noteType,
      content: content ?? this.content,
      pageNumber: pageNumber ?? this.pageNumber,
      paragraphIndex: paragraphIndex ?? this.paragraphIndex,
      highlightColor: highlightColor ?? this.highlightColor,
      annotation: annotation ?? this.annotation,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookNoteEntity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          createdAt == other.createdAt;

  @override
  int get hashCode => id.hashCode ^ createdAt.hashCode;
}
