import 'package:drift/drift.dart';

@DataClassName('ReadingChallenge')
@TableIndex(
    name: 'reading_challenges_dates_idx', columns: {#startDateMs, #endDateMs})
class ReadingChallenges extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();

  /// 'books', 'pages', or 'minutes'
  TextColumn get metricType => text().withDefault(const Constant('books'))();
  IntColumn get targetValue => integer()();
  IntColumn get startDateMs => integer()();
  IntColumn get endDateMs => integer()();
  TextColumn get filterFormat => text().nullable()();
  TextColumn get filterShelfId => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
