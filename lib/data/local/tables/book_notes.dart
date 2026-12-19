import 'package:drift/drift.dart';
import 'books.dart';

@DataClassName('BookNote')
@TableIndex(name: 'book_notes_book_idx', columns: {#bookId})
class BookNotes extends Table {
  TextColumn get id => text()();
  TextColumn get bookId =>
      text().references(Books, #id, onDelete: KeyAction.cascade)();
  TextColumn get noteType =>
      text()(); // 'quote', 'thought', 'character', 'bookmark'
  TextColumn get content => text()(); // Text or OCR-scanned quote
  IntColumn get pageNumber => integer().nullable()();
  IntColumn get paragraphIndex =>
      integer().nullable()(); // 0-based EPUB paragraph coordinate (Schema v8)
  TextColumn get highlightColor =>
      text().nullable()(); // 'amber', 'mint', or null (Schema v8)
  TextColumn get annotation => text()
      .nullable()(); // Optional reader annotation on highlight (Schema v8)
  IntColumn get createdAt => integer()(); // Unix epoch ms

  @override
  Set<Column> get primaryKey => {id};
}
