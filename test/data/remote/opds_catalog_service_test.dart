import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:readsanctuary/core/utils/image_storage_helper.dart';
import 'package:readsanctuary/data/remote/opds_catalog_service.dart';
import 'package:readsanctuary/presentation/screens/opds_browser/opds_browser_screen.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  setUpAll(() {
    registerFallbackValue(Options());
  });

  group('OpdsCatalogService Parser & Auth Tests', () {
    const sampleCalibreOpds = '''
<?xml version="1.0" encoding="UTF-8"?>
<feed xmlns="http://www.w3.org/2005/Atom">
  <title>Calibre Home Library</title>
  <subtitle>Local Wi-Fi Shelf</subtitle>
  <link rel="search" type="application/atom+xml;profile=opds-catalog" href="/opds/search/{searchTerms}" />
  <link rel="next" type="application/atom+xml;profile=opds-catalog" href="/opds/books?offset=20" />
  <entry>
    <id>urn:calibre:nav:authors</id>
    <title>By Author</title>
    <link rel="subsection" type="application/atom+xml;profile=opds-catalog;kind=navigation" href="/opds/navcatalog/authors" />
  </entry>
  <entry>
    <id>urn:calibre:book:42</id>
    <title>Pride and Prejudice</title>
    <author><name>Jane Austen</name></author>
    <published>1813-01-28T00:00:00Z</published>
    <summary>Classic novel of manners.</summary>
    <link rel="http://opds-spec.org/image" type="image/jpeg" href="/get/cover/42/Calibre" />
    <link rel="http://opds-spec.org/acquisition" type="application/pdf" href="/get/PDF/42/Calibre" />
    <link rel="http://opds-spec.org/acquisition" type="application/epub+zip" href="/get/EPUB/42/Calibre" />
  </entry>
</feed>
''';

    test(
        'Parses OPDS nav collections, resolves relative Calibre URLs, prioritizes EPUB, and builds search URL',
        () {
      final feed = OpdsCatalogService.parseFeed(
        sampleCalibreOpds,
        baseUrl: 'http://192.168.1.50:8080/opds',
      );

      expect(feed.title, 'Calibre Home Library');
      expect(feed.nextPageUrl, 'http://192.168.1.50:8080/opds/books?offset=20');
      expect(feed.entries.length, 2);

      final navEntry = feed.entries[0];
      expect(navEntry.isCollection, isTrue);
      expect(
        navEntry.subsectionUrl,
        'http://192.168.1.50:8080/opds/navcatalog/authors',
      );

      final bookEntry = feed.entries[1];
      expect(bookEntry.isCollection, isFalse);
      expect(bookEntry.title, 'Pride and Prejudice');
      expect(bookEntry.authors, ['Jane Austen']);
      expect(bookEntry.publishedYear, '1813');
      expect(
        bookEntry.coverUrl,
        'http://192.168.1.50:8080/get/cover/42/Calibre',
      );
      expect(bookEntry.preferredAcquisition?.isEpub, isTrue);
      expect(
        bookEntry.preferredAcquisition?.href,
        'http://192.168.1.50:8080/get/EPUB/42/Calibre',
      );

      final searchUrl = OpdsCatalogService.buildSearchUrl(feed, 'austen pride');
      expect(
        searchUrl,
        'http://192.168.1.50:8080/opds/search/austen%20pride',
      );
    });

    test(
        'fetchFeed raises OpdsAuthRequiredException on 401 and downloads authenticated EPUB into local storage',
        () async {
      final tempDir = Directory.systemTemp.createTempSync('opds_service_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final mockDio = _MockDio();
      final storage = ImageStorageHelper(baseDirProvider: () async => tempDir);
      final service = OpdsCatalogService(dio: mockDio, storageHelper: storage);

      when(
        () => mockDio.get<String>(
          'http://192.168.1.50:8080/opds',
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<String>(
          requestOptions: RequestOptions(path: 'http://192.168.1.50:8080/opds'),
          statusCode: 401,
          data: '',
        ),
      );

      await expectLater(
        service.fetchFeed('http://192.168.1.50:8080/opds'),
        throwsA(isA<OpdsAuthRequiredException>()),
      );

      // Simulate downloading ZIP/EPUB bytes with Basic Auth headers
      when(
        () => mockDio.get<List<int>>(
          'http://192.168.1.50:8080/get/EPUB/42/Calibre',
          onReceiveProgress: any(named: 'onReceiveProgress'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((invocation) async {
        final opts = invocation.namedArguments[#options] as Options?;
        final expectedAuth =
            'Basic ${base64Encode(utf8.encode('reader:secret'))}';
        expect(opts?.headers?['Authorization'], expectedAuth);
        return Response<List<int>>(
          requestOptions: RequestOptions(
            path: 'http://192.168.1.50:8080/get/EPUB/42/Calibre',
          ),
          statusCode: 200,
          data: [0x50, 0x4B, 0x03, 0x04, 0x14, 0x00], // PK ZIP header
        );
      });

      final relPath = await service.downloadAcquisition(
        const OpdsLink(
          href: 'http://192.168.1.50:8080/get/EPUB/42/Calibre',
          rel: 'http://opds-spec.org/acquisition',
          type: 'application/epub+zip',
        ),
        bookId: 'calibre-42',
        username: 'reader',
        password: 'secret',
      );
      expect(relPath, 'pdfs/calibre-42.epub');
      final saved = await storage.getFile(relPath);
      expect(await saved.exists(), isTrue);
    });
  });

  group('OpdsBrowserScreen Widget Tests', () {
    testWidgets(
        'Renders OPDS navigation subsections and EPUB/PDF acquisition badges',
        (tester) async {
      const feed = OpdsFeed(
        title: 'Calibre Feed',
        feedUrl: 'http://calibre.local/opds',
        entries: [
          OpdsEntry(
            id: 'col-1',
            title: 'Recent Acquisitions',
            subsectionUrl: 'http://calibre.local/opds/recent',
          ),
          OpdsEntry(
            id: 'book-1',
            title: 'Frankenstein',
            authors: ['Mary Shelley'],
            acquisitions: [
              OpdsLink(
                href: 'http://calibre.local/get/epub/1',
                rel: 'http://opds-spec.org/acquisition',
                type: 'application/epub+zip',
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: OpdsBrowserScreen(initialFeed: feed),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Calibre Feed'), findsOneWidget);
      expect(find.text('Recent Acquisitions'), findsOneWidget);
      expect(find.text('Frankenstein'), findsOneWidget);
      expect(find.text('Mary Shelley'), findsOneWidget);
      expect(find.text('EPUB'), findsOneWidget);
    });
  });
}
