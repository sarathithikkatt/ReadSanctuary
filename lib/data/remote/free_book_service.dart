import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xml/xml.dart';

import '../../core/utils/image_storage_helper.dart';
import '../../domain/models/book_metadata.dart';
import 'open_library_api.dart';

/// Service responsible for finding, fetching, and downloading free public domain books
/// and open-access eBooks/PDFs from Standard Ebooks, Project Gutenberg, Internet Archive, and OpenLibrary.
class FreeBookService {
  final Dio _dio;
  final ImageStorageHelper _imageStorageHelper;

  FreeBookService({
    Dio? dio,
    ImageStorageHelper? imageStorageHelper,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 25),
                headers: {
                  'User-Agent':
                      'Mozilla/5.0 (Linux; Android 14; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36',
                  'Accept':
                      'application/json,application/atom+xml,text/html,*/*',
                },
              ),
            ),
        _imageStorageHelper = imageStorageHelper ?? ImageStorageHelper();

  /// Searches for free books and eBooks/PDFs across Standard Ebooks,
  /// OpenLibrary/Internet Archive, and Project Gutenberg.
  Future<List<BookMetadata>> searchFreeBooks(String query,
      {int limit = 20}) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return [];

    // Query Standard Ebooks, OpenLibrary, and Project Gutenberg in parallel
    final futures = await Future.wait([
      searchStandardEbooks(cleanQuery, limit: limit),
      _searchOpenLibrary(cleanQuery, limit: limit),
      _searchGutenberg(cleanQuery, limit: limit),
    ]);

    final standardEbooksResults = futures[0];
    final openLibraryResults = futures[1];
    final gutenbergResults = futures[2];

    return [
      ...standardEbooksResults,
      ...openLibraryResults,
      ...gutenbergResults,
    ];
  }

  /// Searches Standard Ebooks via its public Atom XML feed.
  /// Standard Ebooks provides carefully typeset, modern editions of public domain literature.
  Future<List<BookMetadata>> searchStandardEbooks(String query,
      {int limit = 12}) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return [];

    try {
      final response = await _dio.get(
        'https://standardebooks.org/feeds/atom/all',
        queryParameters: {
          'query': cleanQuery,
          'per-page': limit,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return parseStandardEbooksAtomFeed(response.data.toString());
      }
    } catch (_) {}
    return [];
  }

  /// Fetches new releases and featured works from Standard Ebooks.
  Future<List<BookMetadata>> getStandardEbooksNewReleases(
      {int limit = 12}) async {
    try {
      final response =
          await _dio.get('https://standardebooks.org/feeds/atom/new-releases');
      if (response.statusCode == 200 && response.data != null) {
        final results = parseStandardEbooksAtomFeed(response.data.toString());
        return results.take(limit).toList();
      }
    } catch (_) {}
    return [];
  }

  /// Parses an Atom XML feed from Standard Ebooks into a list of [BookMetadata].
  static List<BookMetadata> parseStandardEbooksAtomFeed(String xmlString) {
    final results = <BookMetadata>[];
    if (xmlString.trim().isEmpty) return results;

    try {
      final document = XmlDocument.parse(xmlString);
      final entries = document.findAllElements('entry');

      for (final entry in entries) {
        // Title
        final title =
            entry.findElements('title').firstOrNull?.innerText.trim() ?? '';
        if (title.isEmpty) continue;

        // Authors
        final authors = <String>[];
        for (final authorElem in entry.findElements('author')) {
          final name =
              authorElem.findElements('name').firstOrNull?.innerText.trim();
          if (name != null && name.isNotEmpty) {
            authors.add(name);
          }
        }

        // Summary / Description
        final summary =
            entry.findElements('summary').firstOrNull?.innerText.trim() ??
                entry.findElements('content').firstOrNull?.innerText.trim();

        // Published year
        String? publishYear;
        final publishedStr =
            entry.findElements('published').firstOrNull?.innerText.trim();
        if (publishedStr != null && publishedStr.length >= 4) {
          publishYear = publishedStr.substring(0, 4);
        }

        // Thumbnail / Cover image
        String? coverUrl;
        for (final child in entry.descendants.whereType<XmlElement>()) {
          if (child.name.local.toLowerCase() == 'thumbnail') {
            final url = child.getAttribute('url');
            if (url != null && url.isNotEmpty) {
              coverUrl = url;
              break;
            }
          }
        }

        // EPUB download URL
        String? epubUrl;
        final links = entry.findElements('link');
        for (final link in links) {
          final type = link.getAttribute('type') ?? '';
          final titleAttr = link.getAttribute('title') ?? '';
          final href = link.getAttribute('href');

          if (href != null && type == 'application/epub+zip') {
            if (titleAttr.toLowerCase().contains('compatible') ||
                titleAttr.toLowerCase().contains('recommended')) {
              epubUrl = href;
              break;
            } else {
              epubUrl ??= href;
            }
          }
        }

        // Fallback to any enclosure link with .epub
        if (epubUrl == null) {
          for (final link in links) {
            final rel = link.getAttribute('rel') ?? '';
            final href = link.getAttribute('href');
            if (rel == 'enclosure' &&
                href != null &&
                href.toLowerCase().contains('.epub')) {
              epubUrl = href;
              break;
            }
          }
        }

        // Normalize URL if relative
        if (epubUrl != null && epubUrl.startsWith('/')) {
          epubUrl = 'https://standardebooks.org$epubUrl';
        }

        results.add(
          BookMetadata(
            title: title,
            authors: authors.isNotEmpty ? authors : ['Unknown Author'],
            description: summary,
            publishYear: publishYear,
            coverUrl: coverUrl,
            freePdfUrl: epubUrl,
            source: 'Standard Ebooks',
            format: 'ebook',
          ),
        );
      }
    } catch (_) {}
    return results;
  }

  /// Fetches popular free public domain classics from Standard Ebooks and Project Gutenberg.
  Future<List<BookMetadata>> getPopularFreeBooks({int limit = 20}) async {
    final results = <BookMetadata>[];
    final seenTitles = <String>{};

    // 1. Fetch Standard Ebooks new releases / featured
    try {
      final seBooks = await getStandardEbooksNewReleases(limit: 8);
      for (final book in seBooks) {
        final key = book.title.toLowerCase().trim();
        if (seenTitles.add(key)) {
          results.add(book);
        }
      }
    } catch (_) {}

    // 2. Fetch Gutenberg top classics via Gutendex
    try {
      final gbResponse = await _dio.get(
        'https://gutendex.com/books/',
        queryParameters: {'page': 1},
      );
      if (gbResponse.statusCode == 200 &&
          gbResponse.data is Map<String, dynamic>) {
        final gutenbergList =
            (gbResponse.data['results'] as List<dynamic>?) ?? [];
        for (final item in gutenbergList.whereType<Map<String, dynamic>>()) {
          final title = item['title']?.toString() ?? 'Unknown';
          final key = title.toLowerCase().trim();
          if (seenTitles.contains(key)) continue;

          final authors = (item['authors'] as List<dynamic>?)
                  ?.map((a) => (a is Map && a['name'] != null)
                      ? _formatGutenbergAuthor(a['name'].toString())
                      : '')
                  .where((a) => a.isNotEmpty)
                  .toList() ??
              [];

          final formats = (item['formats'] as Map<String, dynamic>?) ?? {};
          final coverUrl = formats['image/jpeg']?.toString();
          final downloadUrl = extractGutenbergFormatUrl(formats);

          seenTitles.add(key);
          results.add(
            BookMetadata(
              title: title,
              authors: authors,
              coverUrl: coverUrl,
              freePdfUrl: downloadUrl,
              source: 'Project Gutenberg',
              format: 'ebook',
            ),
          );

          if (results.length >= limit) break;
        }
      }
    } catch (_) {}

    return results;
  }

  /// Searches Open Library and Internet Archive for verified public domain scans.
  Future<List<BookMetadata>> _searchOpenLibrary(String cleanQuery,
      {int limit = 20}) async {
    final results = <BookMetadata>[];
    try {
      final olResponse = await _dio.get(
        'https://openlibrary.org/search.json',
        queryParameters: {
          'q': cleanQuery,
          'fields':
              'title,author_name,cover_i,ia,has_fulltext,public_scan_b,first_publish_year,number_of_pages_median,isbn',
          'limit': limit,
        },
      );

      if (olResponse.statusCode == 200 &&
          olResponse.data is Map<String, dynamic>) {
        final docs = (olResponse.data['docs'] as List<dynamic>?) ?? [];
        for (final doc in docs.whereType<Map<String, dynamic>>()) {
          final isPublicScan = doc['public_scan_b'] == true;
          final iaList = (doc['ia'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [];

          String? freePdfUrl;
          if (isPublicScan && iaList.isNotEmpty) {
            final iaId = iaList.firstWhere(
              (id) => !id.startsWith('isbn_') && !id.startsWith('bwb_'),
              orElse: () => '',
            );
            if (iaId.isNotEmpty) {
              freePdfUrl = 'https://archive.org/download/$iaId/$iaId.pdf';
            }
          }

          final title = doc['title']?.toString() ?? 'Unknown Title';
          final authors = (doc['author_name'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [];

          String? coverUrl;
          if (doc['cover_i'] is int && (doc['cover_i'] as int) > 0) {
            coverUrl = OpenLibraryApi.coverUrlFromId(doc['cover_i'] as int);
          }

          results.add(
            BookMetadata(
              title: title,
              authors: authors,
              publishYear: doc['first_publish_year']?.toString(),
              pageCount: doc['number_of_pages_median'] as int?,
              coverUrl: coverUrl,
              freePdfUrl: freePdfUrl,
              source: freePdfUrl != null ? 'Internet Archive' : 'OpenLibrary',
              format: 'ebook',
            ),
          );
        }
      }
    } catch (_) {}
    return results;
  }

  /// Searches Project Gutenberg via Gutendex.
  Future<List<BookMetadata>> _searchGutenberg(String cleanQuery,
      {int limit = 20}) async {
    final results = <BookMetadata>[];
    try {
      final gbResponse = await _dio.get(
        'https://gutendex.com/books/',
        queryParameters: {'search': cleanQuery},
      );

      if (gbResponse.statusCode == 200 &&
          gbResponse.data is Map<String, dynamic>) {
        final gutenbergList =
            (gbResponse.data['results'] as List<dynamic>?) ?? [];
        for (final item in gutenbergList.whereType<Map<String, dynamic>>()) {
          final title = item['title']?.toString() ?? 'Unknown';
          final authors = (item['authors'] as List<dynamic>?)
                  ?.map((a) => (a is Map && a['name'] != null)
                      ? _formatGutenbergAuthor(a['name'].toString())
                      : '')
                  .where((a) => a.isNotEmpty)
                  .toList() ??
              [];

          final formats = (item['formats'] as Map<String, dynamic>?) ?? {};
          final coverUrl = formats['image/jpeg']?.toString();
          final downloadUrl = extractGutenbergFormatUrl(formats);

          results.add(
            BookMetadata(
              title: title,
              authors: authors,
              coverUrl: coverUrl,
              freePdfUrl: downloadUrl,
              source: 'Project Gutenberg',
              format: 'ebook',
            ),
          );
        }
      }
    } catch (_) {}
    return results;
  }

  /// Looks up a specific book on Project Gutenberg via Gutendex by its ID.
  /// Extracts the download URL for the requested MIME type format (e.g. 'text/plain; charset=us-ascii',
  /// 'application/epub+zip', 'application/pdf'), or chooses the best available format.
  Future<BookMetadata?> getGutenbergBookById(
    int bookId, {
    String? preferredFormat,
  }) async {
    try {
      final response = await _dio.get('https://gutendex.com/books/$bookId/');
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final item = response.data as Map<String, dynamic>;
        final title = item['title']?.toString() ?? 'Unknown';
        final authors = (item['authors'] as List<dynamic>?)
                ?.map((a) => (a is Map && a['name'] != null)
                    ? _formatGutenbergAuthor(a['name'].toString())
                    : '')
                .where((a) => a.isNotEmpty)
                .toList() ??
            [];
        final formats = (item['formats'] as Map<String, dynamic>?) ?? {};
        final coverUrl = formats['image/jpeg']?.toString();
        final downloadUrl = extractGutenbergFormatUrl(
          formats,
          preferredMimeType: preferredFormat,
        );

        return BookMetadata(
          title: title,
          authors: authors,
          coverUrl: coverUrl,
          freePdfUrl: downloadUrl,
          source: 'Project Gutenberg',
          format: 'ebook',
        );
      }
    } catch (_) {}
    return null;
  }

  /// Extracts the best downloadable file URL from Gutendex's formats map.
  /// Handles EPUB, UTF-8/US-ASCII plain text, PDF, and HTML formats.
  static String? extractGutenbergFormatUrl(
    Map<String, dynamic> formats, {
    String? preferredMimeType,
  }) {
    if (preferredMimeType != null) {
      if (formats[preferredMimeType] != null &&
          formats[preferredMimeType].toString().isNotEmpty) {
        return formats[preferredMimeType].toString();
      }
      // Fuzzy/prefix match: e.g. 'text/plain; charset=us-ascii' or 'text/plain' matches 'text/plain; charset=utf-8'
      final baseType = preferredMimeType.split(';').first.trim().toLowerCase();
      for (final entry in formats.entries) {
        final entryBase = entry.key.split(';').first.trim().toLowerCase();
        if (entryBase == baseType &&
            entry.value != null &&
            entry.value.toString().isNotEmpty) {
          return entry.value.toString();
        }
      }
    }

    // Default priority: Reflowable EPUB (compact, fast download ~500KB-1.5MB) -> PDF -> Plain text UTF-8 -> Plain text US-ASCII -> General text -> HTML
    final prioritizedKeys = [
      'application/epub+zip',
      'application/pdf',
      'text/plain; charset=utf-8',
      'text/plain; charset=us-ascii',
      'text/plain',
      'text/html',
    ];

    for (final key in prioritizedKeys) {
      if (formats[key] != null && formats[key].toString().isNotEmpty) {
        return formats[key].toString();
      }
    }

    for (final entry in formats.entries) {
      if (entry.key.startsWith('text/plain') && entry.value != null) {
        return entry.value.toString();
      }
    }

    return null;
  }

  /// Searches specifically for an available free PDF for an existing book by title and author.
  Future<String?> findFreePdfForBook(String title, {String? author}) async {
    final query =
        author != null && author.isNotEmpty ? '$title $author' : title;
    final results = await searchFreeBooks(query, limit: 8);

    for (final book in results) {
      if (book.freePdfUrl != null && book.freePdfUrl!.isNotEmpty) {
        // Basic fuzzy title match
        if (book.title.toLowerCase().contains(title.toLowerCase().trim()) ||
            title.toLowerCase().contains(book.title.toLowerCase().trim())) {
          return book.freePdfUrl;
        }
      }
    }

    // If no exact match, return first available if results exist
    final firstWithPdf = results.firstWhere(
      (b) => b.freePdfUrl != null && b.freePdfUrl!.isNotEmpty,
      orElse: () => const BookMetadata(title: ''),
    );

    return firstWithPdf.freePdfUrl;
  }

  /// Downloads a remote PDF or EPUB and saves it locally in `<AppDocuments>/media/pdfs/{bookId}.(pdf|epub)`.
  /// Automatically resolves fast lightweight formats (e.g. converting 50MB Internet Archive scanned PDFs
  /// to 1.5MB reflowable EPUBs when available), yielding up to 90%+ faster downloads.
  /// Returns the relative path e.g. `'pdfs/{bookId}.pdf'` or `'pdfs/{bookId}.epub'`.
  Future<String> downloadAndSavePdf(
    String url,
    String bookId, {
    void Function(int count, int total)? onProgress,
  }) async {
    String effectiveUrl = url;

    // Optimization for Internet Archive:
    // If given a raw scanned PDF link (frequently 30MB-120MB and heavily rate-limited by IA nodes),
    // probe for the lightweight OCR reflowable EPUB counterpart (~1-2MB) first.
    if (url.contains('archive.org/download/') &&
        url.toLowerCase().endsWith('.pdf')) {
      final epubCandidate = '${url.substring(0, url.length - 4)}.epub';
      try {
        final headRes = await _dio.head(
          epubCandidate,
          options: Options(
            followRedirects: true,
            validateStatus: (status) => status != null && status < 400,
            sendTimeout: const Duration(seconds: 3),
            receiveTimeout: const Duration(seconds: 3),
          ),
        );
        if (headRes.statusCode == 200 || headRes.statusCode == 302) {
          effectiveUrl = epubCandidate;
        }
      } catch (_) {
        // Fall back to original URL
      }
    }

    final isEpub = effectiveUrl.toLowerCase().contains('.epub') ||
        effectiveUrl.toLowerCase().contains('epub');
    final ext = isEpub ? 'epub' : 'pdf';
    return await _imageStorageHelper.downloadAndSavePdf(
      effectiveUrl,
      filename: '$bookId.$ext',
      onProgress: onProgress,
    );
  }

  static String _formatGutenbergAuthor(String raw) {
    // Converts "Austen, Jane" to "Jane Austen"
    final parts = raw.split(',');
    if (parts.length >= 2) {
      return '${parts[1].trim()} ${parts[0].trim()}';
    }
    return raw.trim();
  }
}

final freeBookServiceProvider = Provider<FreeBookService>((ref) {
  return FreeBookService(
    imageStorageHelper: ref.watch(imageStorageHelperProvider),
  );
});
