import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/presentation/providers/series_provider.dart';

Book _makeBook({
  required String id,
  required String title,
  required String status,
  String? seriesName,
  double? seriesIndex,
}) {
  return Book(
    id: id,
    title: title,
    authors: '["Brandon Sanderson"]',
    pageCount: 300,
    format: 'paperback',
    status: status,
    seriesName: seriesName,
    seriesIndex: seriesIndex,
    lastReadPage: 1,
    spineColorHex: 0xFF123456,
    spineTextHex: 0xFFFFFFFF,
    createdAt: 1000,
    updatedAt: 1000,
  );
}

void main() {
  group('seriesListProvider Tests', () {
    test(
        'groups by seriesName, sorts fractional indices canonically, computes finishedCount, and skips Finished/DNF for nextUnread',
        () async {
      final mixedBooks = [
        _makeBook(
          id: 'b-standalone',
          title: 'Elantris',
          status: 'tbr',
          seriesName: null,
        ),
        _makeBook(
          id: 'b-2',
          title: 'Words of Radiance',
          status: 'tbr',
          seriesName: 'Stormlight',
          seriesIndex: 2.0,
        ),
        _makeBook(
          id: 'b-0.5',
          title: 'Dawnshard Prequel',
          status: 'finished',
          seriesName: 'Stormlight',
          seriesIndex: 0.5,
        ),
        _makeBook(
          id: 'b-1.5',
          title: 'Edgedancer',
          status: 'dnf',
          seriesName: 'Stormlight',
          seriesIndex: 1.5,
        ),
        _makeBook(
          id: 'b-1',
          title: 'The Way of Kings',
          status: 'finished',
          seriesName: 'Stormlight',
          seriesIndex: 1.0,
        ),
        _makeBook(
          id: 'b-other',
          title: 'Mistborn',
          status: 'finished',
          seriesName: 'Mistborn',
          seriesIndex: 1.0,
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          allBooksStreamProvider
              .overrideWith((ref) => Stream.value(mixedBooks)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(allBooksStreamProvider.future);
      final result = container.read(seriesListProvider);
      expect(result.hasValue, isTrue);

      final groups = result.requireValue;
      // Standalone book with null series must be excluded
      expect(groups.length, 2);
      expect(
          groups.map((g) => g.seriesName).toList(), ['Mistborn', 'Stormlight']);

      final stormlight = groups[1];
      expect(
        stormlight.books.map((b) => b.seriesIndex).toList(),
        [0.5, 1.0, 1.5, 2.0],
      );
      expect(stormlight.finishedCount, 2); // #0.5 and #1.0 only (DNF excluded)
      expect(stormlight.totalCount, 4);
      expect(stormlight.completionPercent, 50);
      // #0.5 is finished, #1.0 is finished, #1.5 is DNF -> nextUnread must skip DNF and pick #2.0!
      expect(stormlight.nextUnread?.id, 'b-2');

      final mistborn = groups[0];
      expect(mistborn.finishedCount, 1);
      expect(mistborn.completionPercent, 100);
      expect(mistborn.nextUnread, isNull);
    });
  });
}
