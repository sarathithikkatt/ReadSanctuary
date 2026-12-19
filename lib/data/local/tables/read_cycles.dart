import 'package:drift/drift.dart';
import 'books.dart';

@DataClassName('ReadCycle')
@TableIndex(name: 'read_cycles_book_idx', columns: {#bookId})
@TableIndex(name: 'read_cycles_finished_idx', columns: {#finishedAt})
class ReadCycles extends Table {
  TextColumn get id => text()();
  TextColumn get bookId =>
      text().references(Books, #id, onDelete: KeyAction.cascade)();
  IntColumn get cycleNumber => integer().withDefault(const Constant(1))();
  IntColumn get startedAt => integer().nullable()();
  IntColumn get finishedAt => integer().nullable()();
  RealColumn get rating => real().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
