import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xml/xml.dart';

import '../../core/utils/image_storage_helper.dart';

/// Saved OPDS / Calibre server bookmark (credentials are never persisted to disk).
class OpdsCatalogSource {
  final String id;
  final String name;
  final String url;
  final String? username;

  const OpdsCatalogSource({
    required this.id,
    required this.name,
    required this.url,
    this.username,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'url': url,
        'username': username,
      };

  factory OpdsCatalogSource.fromJson(Map<String, dynamic> json) {
    return OpdsCatalogSource(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'OPDS Catalog',
      url: json['url']?.toString() ?? '',
      username: json['username']?.toString(),
    );
  }
}

/// Atom `<link>` parsed from an OPDS 1.2 feed or entry.
class OpdsLink {
  final String href;
  final String rel;
  final String type;
  final String? title;

  const OpdsLink({
    required this.href,
    required this.rel,
    required this.type,
    this.title,
  });

  bool get isAcquisition => rel.contains('acquisition');

  bool get isEpub =>
      type.toLowerCase().contains('application/epub+zip') ||
      href.toLowerCase().contains('.epub');

  bool get isPdf =>
      type.toLowerCase().contains('application/pdf') ||
      href.toLowerCase().contains('.pdf');

  bool get isAtomNavigation =>
      type.toLowerCase().contains('application/atom+xml') && !isAcquisition;

  String get formatBadge {
    if (isEpub) return 'EPUB';
    if (isPdf) return 'PDF';
    return 'EBOOK';
  }
}

/// Parsed OPDS catalog entry (either a downloadable book or a collection subsection).
class OpdsEntry {
  final String id;
  final String title;
  final List<String> authors;
  final String? summary;
  final String? publishedYear;
  final String? coverUrl;
  final String? thumbnailUrl;
  final String? subsectionUrl;
  final List<OpdsLink> acquisitions;

  const OpdsEntry({
    required this.id,
    required this.title,
    this.authors = const [],
    this.summary,
    this.publishedYear,
    this.coverUrl,
    this.thumbnailUrl,
    this.subsectionUrl,
    this.acquisitions = const [],
  });

  bool get isCollection => subsectionUrl != null && acquisitions.isEmpty;

  /// Picks the best acquisition link, prioritizing reflowable EPUB over PDF.
  OpdsLink? get preferredAcquisition {
    if (acquisitions.isEmpty) return null;
    for (final link in acquisitions) {
      if (link.isEpub) return link;
    }
    for (final link in acquisitions) {
      if (link.isPdf) return link;
    }
    return acquisitions.first;
  }
}

/// Parsed OPDS 1.2 Atom XML feed.
class OpdsFeed {
  final String title;
  final String? subtitle;
  final String feedUrl;
  final List<OpdsEntry> entries;
  final String? nextPageUrl;
  final String? prevPageUrl;
  final String? searchTemplateUrl;

  const OpdsFeed({
    required this.title,
    this.subtitle,
    required this.feedUrl,
    required this.entries,
    this.nextPageUrl,
    this.prevPageUrl,
    this.searchTemplateUrl,
  });
}

/// Raised when an OPDS / Calibre server responds with HTTP 401.
class OpdsAuthRequiredException implements Exception {
  final String message;
  const OpdsAuthRequiredException([
    this.message = 'Authentication required for this OPDS / Calibre catalog.',
  ]);

  @override
  String toString() => message;
}

/// Clean-room OPDS 1.2 Atom/XML catalog client supporting local Wi-Fi Calibre
/// content servers and public DRM-free OPDS catalogs.
class OpdsCatalogService {
  static const String _prefsKey = 'shelfcraft_opds_catalogs_v1';

  static const List<OpdsCatalogSource> builtInCatalogs = [
    OpdsCatalogSource(
      id: 'standard_ebooks',
      name: 'Standard Ebooks',
      url: 'https://standardebooks.org/feeds/opds',
    ),
    OpdsCatalogSource(
      id: 'gutenberg',
      name: 'Project Gutenberg',
      url: 'https://m.gutenberg.org/ebooks.opds/',
    ),
  ];

  final Dio _dio;
  final ImageStorageHelper _storageHelper;

  OpdsCatalogService({
    Dio? dio,
    ImageStorageHelper? storageHelper,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 25),
                followRedirects: true,
                headers: const {
                  'Accept':
                      'application/atom+xml, application/xml, text/xml, */*',
                  'User-Agent': 'ReadSanctuary/1.3 (OPDS Client)',
                },
              ),
            ),
        _storageHelper = storageHelper ?? ImageStorageHelper();

  /// Encodes optional HTTP Basic Auth header for Calibre / private OPDS servers.
  static Map<String, String> buildAuthHeaders({
    String? username,
    String? password,
  }) {
    if (username == null || username.trim().isEmpty) {
      return const {};
    }
    final token =
        base64Encode(utf8.encode('${username.trim()}:${password ?? ''}'));
    return {'Authorization': 'Basic $token'};
  }

  /// Resolves relative OPDS hrefs (common in Calibre `/opds/...`) against [baseUrl].
  static String resolveUrl(String baseUrl, String href) {
    final trimmed = href.trim();
    if (trimmed.isEmpty) return baseUrl;
    final parsed = Uri.tryParse(trimmed);
    if (parsed != null && parsed.hasScheme) {
      return trimmed;
    }
    final base = Uri.tryParse(baseUrl);
    if (base == null) return trimmed;
    return base.resolve(trimmed).toString();
  }

  /// Parses an OPDS 1.2 Atom XML feed document cleanly into [OpdsFeed].
  static OpdsFeed parseFeed(
    String xmlString, {
    required String baseUrl,
  }) {
    if (xmlString.trim().isEmpty) {
      return OpdsFeed(
        title: 'Empty Feed',
        feedUrl: baseUrl,
        entries: const [],
      );
    }

    final doc = XmlDocument.parse(xmlString);
    final feedElem = doc.findAllElements('feed').firstOrNull ?? doc.rootElement;

    final feedTitle =
        feedElem.findElements('title').firstOrNull?.innerText.trim() ??
            'OPDS Catalog';
    final feedSubtitle =
        feedElem.findElements('subtitle').firstOrNull?.innerText.trim();

    String? nextPageUrl;
    String? prevPageUrl;
    String? searchTemplateUrl;

    for (final link in feedElem.findElements('link')) {
      final rel = (link.getAttribute('rel') ?? '').toLowerCase();
      final href = link.getAttribute('href') ?? '';
      final type = (link.getAttribute('type') ?? '').toLowerCase();
      if (href.isEmpty) continue;

      if (rel == 'next') {
        nextPageUrl = resolveUrl(baseUrl, href);
      } else if (rel == 'previous' || rel == 'prev') {
        prevPageUrl = resolveUrl(baseUrl, href);
      } else if (rel == 'search') {
        // Direct search URI template (common in Calibre: /opds/search/{searchTerms})
        // or OpenSearch template URL
        if (href.contains('{searchTerms}') ||
            href.contains('%7BsearchTerms%7D') ||
            type.contains('application/atom+xml')) {
          searchTemplateUrl = resolveUrl(baseUrl, href)
              .replaceAll('%7BsearchTerms%7D', '{searchTerms}');
        }
      }
    }

    final entries = <OpdsEntry>[];
    for (final entryElem in feedElem.findElements('entry')) {
      final title =
          entryElem.findElements('title').firstOrNull?.innerText.trim() ?? '';
      if (title.isEmpty) continue;

      final id =
          entryElem.findElements('id').firstOrNull?.innerText.trim() ?? title;

      final authors = <String>[];
      for (final authorElem in entryElem.findElements('author')) {
        final name =
            authorElem.findElements('name').firstOrNull?.innerText.trim();
        if (name != null && name.isNotEmpty) {
          authors.add(name);
        }
      }

      final summary =
          entryElem.findElements('summary').firstOrNull?.innerText.trim() ??
              entryElem.findElements('content').firstOrNull?.innerText.trim();

      String? publishedYear;
      final issued =
          entryElem.findElements('published').firstOrNull?.innerText.trim() ??
              entryElem.findElements('updated').firstOrNull?.innerText.trim();
      if (issued != null && issued.length >= 4) {
        publishedYear = issued.substring(0, 4);
      }

      String? coverUrl;
      String? thumbnailUrl;
      String? subsectionUrl;
      final acquisitions = <OpdsLink>[];

      for (final linkElem in entryElem.findElements('link')) {
        final href = linkElem.getAttribute('href') ?? '';
        if (href.isEmpty) continue;
        final resolvedHref = resolveUrl(baseUrl, href);
        final rel = (linkElem.getAttribute('rel') ?? '').toLowerCase();
        final type = (linkElem.getAttribute('type') ?? '').toLowerCase();
        final linkTitle = linkElem.getAttribute('title');

        if (rel == 'http://opds-spec.org/image' || rel == 'image') {
          coverUrl ??= resolvedHref;
        } else if (rel == 'http://opds-spec.org/image/thumbnail' ||
            rel == 'thumbnail') {
          thumbnailUrl ??= resolvedHref;
        } else if (rel.contains('acquisition') ||
            type.contains('application/epub+zip') ||
            type.contains('application/pdf')) {
          // Only treat supported DRM-free eBook acquisition formats as downloadable items
          final isSupportedFormat = type.contains('epub') ||
              type.contains('pdf') ||
              resolvedHref.toLowerCase().contains('.epub') ||
              resolvedHref.toLowerCase().contains('.pdf') ||
              rel.contains('acquisition/open-access') ||
              rel == 'http://opds-spec.org/acquisition';
          if (isSupportedFormat) {
            acquisitions.add(
              OpdsLink(
                href: resolvedHref,
                rel: rel.isEmpty ? 'http://opds-spec.org/acquisition' : rel,
                type: type,
                title: linkTitle,
              ),
            );
          }
        } else if (type.contains('application/atom+xml') ||
            rel == 'subsection' ||
            rel.startsWith('http://opds-spec.org/sort') ||
            rel == 'alternate') {
          subsectionUrl ??= resolvedHref;
        }
      }

      entries.add(
        OpdsEntry(
          id: id,
          title: title,
          authors: authors,
          summary: summary,
          publishedYear: publishedYear,
          coverUrl: coverUrl ?? thumbnailUrl,
          thumbnailUrl: thumbnailUrl ?? coverUrl,
          subsectionUrl: subsectionUrl,
          acquisitions: acquisitions,
        ),
      );
    }

    return OpdsFeed(
      title: feedTitle,
      subtitle: feedSubtitle,
      feedUrl: baseUrl,
      entries: entries,
      nextPageUrl: nextPageUrl,
      prevPageUrl: prevPageUrl,
      searchTemplateUrl: searchTemplateUrl,
    );
  }

  /// Builds a catalog search URL for [query] from [feed]'s search template or base URL.
  static String buildSearchUrl(OpdsFeed feed, String query) {
    final encoded = Uri.encodeComponent(query.trim());
    final template = feed.searchTemplateUrl;
    if (template != null &&
        (template.contains('{searchTerms}') ||
            template.contains('%7BsearchTerms%7D'))) {
      return template
          .replaceAll('{searchTerms}', encoded)
          .replaceAll('%7BsearchTerms%7D', encoded);
    }
    final uri = Uri.parse(feed.feedUrl);
    final updatedQuery = Map<String, String>.from(uri.queryParameters);
    updatedQuery['query'] = query.trim();
    return uri.replace(queryParameters: updatedQuery).toString();
  }

  /// Fetches and parses an OPDS feed at [url], optionally using HTTP Basic Auth.
  Future<OpdsFeed> fetchFeed(
    String url, {
    String? username,
    String? password,
  }) async {
    try {
      final response = await _dio.get<String>(
        url,
        options: Options(
          responseType: ResponseType.plain,
          headers: buildAuthHeaders(username: username, password: password),
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      if (response.statusCode == 401) {
        throw const OpdsAuthRequiredException();
      }
      if (response.statusCode == null || response.statusCode! >= 400) {
        throw StateError(
            'HTTP ${response.statusCode ?? 'error'} from OPDS feed');
      }
      return parseFeed(response.data ?? '', baseUrl: url);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw const OpdsAuthRequiredException();
      }
      rethrow;
    }
  }

  /// Downloads an OPDS EPUB or PDF acquisition into `<AppDocs>/media/pdfs/`
  /// and returns the relative path.
  Future<String> downloadAcquisition(
    OpdsLink acquisition, {
    required String bookId,
    String? username,
    String? password,
    void Function(int count, int total)? onProgress,
  }) async {
    final response = await _dio.get<List<int>>(
      acquisition.href,
      onReceiveProgress: onProgress,
      options: Options(
        responseType: ResponseType.bytes,
        headers: {
          ...buildAuthHeaders(username: username, password: password),
          'Accept': 'application/epub+zip, application/pdf, */*',
        },
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    if (response.statusCode == 401) {
      throw const OpdsAuthRequiredException();
    }
    if (response.data == null ||
        response.statusCode == null ||
        response.statusCode! >= 400) {
      throw StateError(
        'Failed to download eBook (HTTP ${response.statusCode ?? 'error'}).',
      );
    }

    final bytes = Uint8List.fromList(response.data!);
    final isZipOrEpub = acquisition.isEpub ||
        (bytes.length >= 4 &&
            bytes[0] == 0x50 &&
            bytes[1] == 0x4B &&
            bytes[2] == 0x03 &&
            bytes[3] == 0x04);
    final ext = isZipOrEpub ? 'epub' : 'pdf';
    return _storageHelper.savePdfBytes(bytes, filename: '$bookId.$ext');
  }

  /// Downloads an OPDS cover image into `<AppDocs>/media/covers/`, returning the relative path.
  Future<String?> downloadCover(
    String coverUrl, {
    String? username,
    String? password,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        coverUrl,
        options: Options(
          responseType: ResponseType.bytes,
          headers: buildAuthHeaders(username: username, password: password),
        ),
      );
      final data = response.data;
      if (data == null || data.isEmpty) return null;
      return _storageHelper.saveCoverBytes(Uint8List.fromList(data));
    } catch (_) {
      return null;
    }
  }

  Future<List<OpdsCatalogSource>> loadSavedCatalogs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) {
        return List<OpdsCatalogSource>.from(builtInCatalogs);
      }
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final list = decoded
            .whereType<Map<String, dynamic>>()
            .map(OpdsCatalogSource.fromJson)
            .where((c) => c.url.isNotEmpty)
            .toList();
        if (list.isNotEmpty) return list;
      }
    } catch (_) {}
    return List<OpdsCatalogSource>.from(builtInCatalogs);
  }

  Future<void> saveCatalogs(List<OpdsCatalogSource> catalogs) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey,
        jsonEncode(catalogs.map((c) => c.toJson()).toList()),
      );
    } catch (_) {}
  }
}

final opdsCatalogServiceProvider = Provider<OpdsCatalogService>((ref) {
  return OpdsCatalogService(
    storageHelper: ref.watch(imageStorageHelperProvider),
  );
});
