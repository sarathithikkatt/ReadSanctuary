import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/backup/backup_diff_preview.dart';
import 'package:readsanctuary/data/backup/restore_backup_service.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/presentation/screens/settings_backup/dialogs/rsbk_conflict_review_sheet.dart';

void main() {
  group('RsbkConflictReviewSheet Widget Tests', () {
    testWidgets(
        'Displays diff summary, per-book conflict toggle, and returns custom decisions at 2.0x scale',
        (tester) async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final dummyLocalBook = Book(
        id: 'book-1',
        title: 'Dune',
        authors: '["Frank Herbert"]',
        pageCount: 412,
        format: 'paperback',
        status: 'finished',
        lastReadPage: 412,
        spineColorHex: 0xFF123456,
        spineTextHex: 0xFFFFFFFF,
        createdAt: now - 100000,
        updatedAt: now + 5000,
      );

      final preview = BackupDiffPreview(
        schemaVersion: 4,
        appVersion: '1.3.0',
        deviceId: 'tablet-dev',
        exportedAt: now,
        unchangedBooksCount: 4,
        shelvesToAddOrUpdate: 1,
        sessionsToAdd: 2,
        notesToAdd: 1,
        readCyclesToAdd: 1,
        challengesToAddOrUpdate: 1,
        bookChanges: [
          const BookConflictItem(
            decisionKey: 'book-new',
            incomingId: 'book-new',
            title: 'Foundation',
            localBook: null,
            incomingRaw: {'id': 'book-new', 'title': 'Foundation'},
            localUpdatedAt: 0,
            incomingUpdatedAt: 1000,
            fieldDiffs: [
              BackupFieldDiff(
                fieldLabel: 'Status',
                localValue: 'Not in library',
                incomingValue: 'tbr',
              ),
            ],
            defaultResolution: ConflictResolution.useBackup,
          ),
          BookConflictItem(
            decisionKey: 'book-1',
            incomingId: 'book-1',
            title: 'Dune',
            localBook: dummyLocalBook,
            incomingRaw: {'id': 'book-1', 'title': 'Dune', 'status': 'reading'},
            localUpdatedAt: now + 5000,
            incomingUpdatedAt: now - 1000,
            fieldDiffs: const [
              BackupFieldDiff(
                fieldLabel: 'Status',
                localValue: 'finished',
                incomingValue: 'reading',
              ),
            ],
            defaultResolution: ConflictResolution.keepLocal,
          ),
        ],
      );

      RsbkReviewDecision? returned;

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
            child: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      returned = await RsbkConflictReviewSheet.show(
                        context,
                        preview: preview,
                      );
                    },
                    child: const Text('Open Review'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Review'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Review Backup Diff & Conflicts'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Dune'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Dune'), findsOneWidget);

      // Tap bulk "Use All Backup" so Dune overrides keepLocal default -> useBackup
      await tester.scrollUntilVisible(
        find.text('Use All Backup'),
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Use All Backup'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Apply Restore'));
      await tester.pumpAndSettle();

      expect(returned, isNotNull);
      expect(returned!.mode, RestoreMode.smartMerge);
      expect(
        returned!.bookDecisions['book-1'],
        ConflictResolution.useBackup,
      );
      expect(
        returned!.bookDecisions['book-new'],
        ConflictResolution.useBackup,
      );
    });
  });
}
