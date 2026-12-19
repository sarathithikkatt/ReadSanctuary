import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/book_formats.dart';
import '../../../core/constants/reading_statuses.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/color_extractor.dart';
import '../../../data/local/database.dart';
import '../../../data/remote/opds_catalog_service.dart';
import '../epub_reader/epub_reader_screen.dart';
import '../pdf_reader/pdf_reader_screen.dart';

/// Clean-room OPDS 1.2 & Calibre Wi-Fi Catalog Browser for pulling DRM-free
/// EPUB/PDF titles directly into the local library.
class OpdsBrowserScreen extends ConsumerStatefulWidget {
  final String? initialUrl;
  final OpdsFeed? initialFeed;

  const OpdsBrowserScreen({
    super.key,
    this.initialUrl,
    this.initialFeed,
  });

  @override
  ConsumerState<OpdsBrowserScreen> createState() => _OpdsBrowserScreenState();
}

class _OpdsBrowserScreenState extends ConsumerState<OpdsBrowserScreen> {
  static const _uuid = Uuid();
  final TextEditingController _searchCtrl = TextEditingController();
  final List<OpdsFeed> _history = [];
  List<OpdsCatalogSource> _catalogs = List.from(OpdsCatalogService.builtInCatalogs);
  OpdsCatalogSource? _activeCatalog;
  String? _sessionPassword;
  OpdsFeed? _currentFeed;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.initialFeed != null) {
      _currentFeed = widget.initialFeed;
    } else {
      _initCatalogs();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _initCatalogs() async {
    final service = ref.read(opdsCatalogServiceProvider);
    final saved = await service.loadSavedCatalogs();
    if (!mounted) return;
    setState(() {
      _catalogs = saved;
      _activeCatalog = saved.isNotEmpty ? saved.first : null;
    });
    final startUrl = widget.initialUrl ?? _activeCatalog?.url;
    if (startUrl != null && startUrl.isNotEmpty) {
      await _loadUrl(startUrl, pushHistory: false);
    }
  }

  Future<void> _loadUrl(
    String url, {
    bool pushHistory = true,
  }) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final service = ref.read(opdsCatalogServiceProvider);
      final feed = await service.fetchFeed(
        url,
        username: _activeCatalog?.username,
        password: _sessionPassword,
      );
      if (!mounted) return;
      setState(() {
        if (pushHistory && _currentFeed != null) {
          _history.add(_currentFeed!);
        }
        _currentFeed = feed;
        _isLoading = false;
      });
    } on OpdsAuthRequiredException {
      if (!mounted) return;
      setState(() => _isLoading = false);
      final retry = await _promptAuthCredentials();
      if (retry) {
        await _loadUrl(url, pushHistory: pushHistory);
      } else if (mounted) {
        setState(() {
          _errorMessage = 'Authentication required to open $url.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load OPDS feed: $e';
      });
    }
  }

  Future<bool> _promptAuthCredentials() async {
    final userCtrl =
        TextEditingController(text: _activeCatalog?.username ?? '');
    final passCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Calibre / OPDS Login'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: userCtrl,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password (session only)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Connect'),
          ),
        ],
      ),
    );

    if (ok == true) {
      final user = userCtrl.text.trim();
      _sessionPassword = passCtrl.text;
      if (_activeCatalog != null && user.isNotEmpty) {
        _activeCatalog = OpdsCatalogSource(
          id: _activeCatalog!.id,
          name: _activeCatalog!.name,
          url: _activeCatalog!.url,
          username: user,
        );
      }
    }
    userCtrl.dispose();
    passCtrl.dispose();
    return ok == true;
  }

  Future<void> _showAddCatalogDialog() async {
    final nameCtrl = TextEditingController(text: 'Calibre Library');
    final urlCtrl =
        TextEditingController(text: 'http://192.168.1.50:8080/opds');
    final userCtrl = TextEditingController();

    final added = await showDialog<OpdsCatalogSource>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add OPDS / Calibre Server'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Catalog Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: urlCtrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'OPDS Feed URL',
                  hintText: 'http://192.168.1.50:8080/opds',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: userCtrl,
                decoration: const InputDecoration(
                  labelText: 'Username (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final url = urlCtrl.text.trim();
              if (url.isEmpty) return;
              Navigator.pop(
                ctx,
                OpdsCatalogSource(
                  id: _uuid.v4(),
                  name: nameCtrl.text.trim().isEmpty
                      ? url
                      : nameCtrl.text.trim(),
                  url: url,
                  username: userCtrl.text.trim().isEmpty
                      ? null
                      : userCtrl.text.trim(),
                ),
              );
            },
            child: const Text('Save & Connect'),
          ),
        ],
      ),
    );

    nameCtrl.dispose();
    urlCtrl.dispose();
    userCtrl.dispose();

    if (added != null) {
      final updated = [..._catalogs, added];
      setState(() {
        _catalogs = updated;
        _activeCatalog = added;
        _history.clear();
        _sessionPassword = null;
      });
      await ref.read(opdsCatalogServiceProvider).saveCatalogs(updated);
      await _loadUrl(added.url, pushHistory: false);
    }
  }

  Future<String?> _pickTargetShelf() async {
    final shelfDao = ref.read(shelfDaoProvider);
    final shelves = await shelfDao.getAllShelves();
    if (shelves.isEmpty || !mounted) return null;
    if (shelves.length == 1) return shelves.first.id;

    return showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Add to Shelf'),
        children: shelves
            .map(
              (s) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, s.id),
                child: Text(s.name),
              ),
            )
            .toList(),
      ),
    );
  }

  Future<void> _downloadAndImportEntry(
    OpdsEntry entry,
    OpdsLink link,
  ) async {
    final bookDao = ref.read(bookDaoProvider);
    final shelfDao = ref.read(shelfDaoProvider);
    final service = ref.read(opdsCatalogServiceProvider);

    final duplicate = await bookDao.findDuplicateBook(
      title: entry.title,
      authors: entry.authors,
    );
    if (duplicate != null && mounted) {
      final addAnyway = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Duplicate Book Detected'),
          content: Text(
            '"${duplicate.title}" is already in your library. Download and add another copy?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Skip'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Add Anyway'),
            ),
          ],
        ),
      );
      if (addAnyway != true) return;
    }

    final shelfId = await _pickTargetShelf();
    if (shelfId == null || !mounted) return;

    final bookId = _uuid.v4();
    double progress = 0.0;
    StateSetter? dialogSetState;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatefulBuilder(
        builder: (_, setDialogState) {
          dialogSetState = setDialogState;
          return AlertDialog(
            title: const Text('Downloading from OPDS...'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: progress > 0 ? progress : null),
                const SizedBox(height: 10),
                Text(
                  progress > 0
                      ? '${(progress * 100).toStringAsFixed(0)}%'
                      : entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );

    try {
      final coverFuture = entry.coverUrl != null
          ? service.downloadCover(
              entry.coverUrl!,
              username: _activeCatalog?.username,
              password: _sessionPassword,
            )
          : Future<String?>.value(null);

      final localFileFuture = service.downloadAcquisition(
        link,
        bookId: bookId,
        username: _activeCatalog?.username,
        password: _sessionPassword,
        onProgress: (received, total) {
          if (total > 0 && dialogSetState != null) {
            dialogSetState!(() => progress = received / total);
          }
        },
      );

      final results = await Future.wait([localFileFuture, coverFuture]);
      final localPath = results[0]!;
      final coverPath = results[1];
      final now = DateTime.now().millisecondsSinceEpoch;
      final colors = ColorExtractor.generateFromTitle(entry.title);

      await bookDao.insertBook(
        BooksCompanion.insert(
          id: bookId,
          title: entry.title,
          description: drift.Value(entry.summary),
          publishYear: drift.Value(entry.publishedYear),
          authors: jsonEncode(
            entry.authors.isNotEmpty ? entry.authors : ['Unknown Author'],
          ),
          format: drift.Value(BookFormat.ebook.id),
          status: ReadingStatus.tbr.id,
          coverPath: drift.Value(coverPath),
          pdfPath: drift.Value(localPath),
          spineColorHex: colors.spineColorHex,
          spineTextHex: colors.spineTextHex,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final existingItems = await shelfDao.getItemsForShelf(shelfId);
      await shelfDao.insertShelfItem(
        ShelfItemsCompanion.insert(
          id: _uuid.v4(),
          shelfId: shelfId,
          itemType: 'book',
          bookId: drift.Value(bookId),
          positionIndex: existingItems.length,
        ),
      );

      final savedBook = await bookDao.getBookById(bookId);
      if (mounted) Navigator.of(context).pop();

      if (mounted && savedBook != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added "${entry.title}" (${link.formatBadge})'),
            action: SnackBarAction(
              label: 'Read Now',
              onPressed: () {
                if (localPath.toLowerCase().endsWith('.epub')) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => EpubReaderScreen(book: savedBook),
                    ),
                  );
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PdfReaderScreen(book: savedBook),
                    ),
                  );
                }
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final feed = _currentFeed;

    return Scaffold(
      appBar: AppBar(
        leading: _history.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Previous Catalog Page',
                onPressed: () {
                  setState(() {
                    _currentFeed = _history.removeLast();
                    _errorMessage = null;
                  });
                },
              )
            : null,
        title: Text(feed?.title ?? 'OPDS & Calibre Sync'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_link),
            tooltip: 'Add OPDS / Calibre Server',
            onPressed: _showAddCatalogDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                for (final cat in _catalogs)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat.name),
                      selected: _activeCatalog?.id == cat.id,
                      onSelected: (_) {
                        setState(() {
                          _activeCatalog = cat;
                          _history.clear();
                          _sessionPassword = null;
                        });
                        _loadUrl(cat.url, pushHistory: false);
                      },
                    ),
                  ),
              ],
            ),
          ),
          if (feed != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Search OPDS / Calibre catalog...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (q) {
                        if (q.trim().isEmpty) return;
                        final url = OpdsCatalogService.buildSearchUrl(feed, q);
                        _loadUrl(url);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      final q = _searchCtrl.text.trim();
                      if (q.isEmpty) return;
                      final url = OpdsCatalogService.buildSearchUrl(feed, q);
                      _loadUrl(url);
                    },
                    child: const Text('Go'),
                  ),
                ],
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: _buildBody(feed),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(OpdsFeed? feed) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 42, color: Colors.grey),
              const SizedBox(height: 10),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              if (_activeCatalog != null)
                ElevatedButton(
                  onPressed: () =>
                      _loadUrl(_activeCatalog!.url, pushHistory: false),
                  child: const Text('Retry'),
                ),
            ],
          ),
        ),
      );
    }
    if (feed == null || feed.entries.isEmpty) {
      return const Center(
        child: Text('Select an OPDS or Calibre catalog above to browse.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: feed.entries.length + (feed.nextPageUrl != null ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == feed.entries.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Next Page'),
              onPressed: () => _loadUrl(feed.nextPageUrl!),
            ),
          );
        }

        final entry = feed.entries[index];
        final preferred = entry.preferredAcquisition;
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: entry.thumbnailUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: CachedNetworkImage(
                      imageUrl: entry.thumbnailUrl!,
                      width: 48,
                      height: 70,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) =>
                          const Icon(Icons.menu_book_outlined, size: 36),
                    ),
                  )
                : Icon(
                    entry.isCollection
                        ? Icons.folder_open_outlined
                        : Icons.menu_book_outlined,
                    size: 36,
                    color: AppColors.primaryBurgundy,
                  ),
            title: Text(
              entry.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.authors.isNotEmpty)
                  Text(entry.authors.join(', ')),
                if (entry.summary != null && entry.summary!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      entry.summary!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                if (entry.acquisitions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final link in entry.acquisitions)
                          ActionChip(
                            visualDensity: VisualDensity.compact,
                            avatar: const Icon(Icons.download, size: 15),
                            label: Text(link.formatBadge),
                            onPressed: () =>
                                _downloadAndImportEntry(entry, link),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
            trailing: entry.subsectionUrl != null && entry.acquisitions.isEmpty
                ? const Icon(Icons.chevron_right)
                : null,
            onTap: entry.subsectionUrl != null && entry.acquisitions.isEmpty
                ? () => _loadUrl(entry.subsectionUrl!)
                : (preferred != null
                    ? () => _downloadAndImportEntry(entry, preferred)
                    : null),
          ),
        );
      },
    );
  }
}
