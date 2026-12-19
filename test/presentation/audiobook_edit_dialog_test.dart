import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/presentation/screens/book_detail/dialogs/edit_book_dialog.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets(
      'EditBookDialog renders hh:mm duration fields instead of Page Count for audiobooks',
      (tester) async {
    const audiobook = Book(
      id: 'ab-widget-1',
      title: 'Dune Audiobook',
      authors: '["Frank Herbert"]',
      pageCount: 658,
      format: 'audiobook',
      status: 'reading',
      lastReadPage: 1,
      totalDurationMinutes: 1260, // 21:00
      listenedDurationMinutes: 630, // 10:30
      spineColorHex: 0xFF8B4513,
      spineTextHex: 0xFFFFFFFF,
      createdAt: 1000,
      updatedAt: 1000,
    );

    await db.bookDao.insertBook(audiobook.toCompanion(false));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditBookDialog(book: audiobook, bookDao: db.bookDao),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('audiobook_total_duration_field')),
        findsOneWidget);
    expect(find.byKey(const Key('audiobook_listened_duration_field')),
        findsOneWidget);
    expect(find.byKey(const Key('book_page_count_field')), findsNothing);
    expect(find.text('21:00'), findsOneWidget);
    expect(find.text('10:30'), findsOneWidget);

    // Update listened duration and save
    await tester.enterText(
      find.byKey(const Key('audiobook_listened_duration_field')),
      '15:45',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final updated = await db.bookDao.getBookById('ab-widget-1');
    expect(updated?.listenedDurationMinutes, 15 * 60 + 45);
    expect(updated?.totalDurationMinutes, 1260);
  });
}
