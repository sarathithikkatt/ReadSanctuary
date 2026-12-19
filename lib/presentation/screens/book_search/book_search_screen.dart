import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/book_formats.dart';
import '../../../core/constants/reading_statuses.dart';
import '../../../core/utils/color_extractor.dart';
import '../../../core/utils/image_storage_helper.dart';
import '../../../data/local/database.dart';
import '../../../data/remote/book_lookup_service.dart';
import '../../../data/remote/free_book_service.dart';
import '../../../domain/models/book_metadata.dart';
import '../epub_reader/epub_reader_screen.dart';
import '../opds_browser/opds_browser_screen.dart';
import '../pdf_reader/pdf_reader_screen.dart';

/// Screen allowing users to search books across multiple sources (OpenLibrary,
/// Internet Archive, Project Gutenberg, and Google Books), detect free readable PDFs,
/// download free books, upload their own PDFs, and add them directly to their shelves.
class BookSearchScreen extends ConsumerStatefulWidget {
  final String? initialShelfId;
  final bool initialFilterFreeOnly;

  const BookSearchScreen({
    super.key,
    this.initialShelfId,
    this.initialFilterFreeOnly = false,
  });

  @override
  ConsumerState<BookSearchScreen> createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends ConsumerState<BookSearchScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<BookMetadata> _results = [];
  bool _isLoading = false;
  late bool _filterFreeOnly;
  String? _errorMessage;
  static const _uuid = Uuid();

  @override
  void initState() {
    super.initState();
    _filterFreeOnly = widget.initialFilterFreeOnly;
    if (_filterFreeOnly) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadPopularFreeBooks();
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPopularFreeBooks() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final freeBookService = ref.read(freeBookServiceProvider);
      final popular = await freeBookService.getPopularFreeBooks(limit: 25);

      if (mounted) {
        setState(() {
          _results = popular;
          _isLoading = false;
          if (popular.isEmpty) {
            _errorMessage =
                'Could not load popular books. Try searching by title or author.';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load popular books: $e';
        });
      }
    }
  }

  Future<void> _performSearch() async {
    final query = _searchCtrl.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final freeBookService = ref.read(freeBookServiceProvider);
      final lookupService = ref.read(bookLookupServiceProvider);

      // Query both services in parallel
      final futures = await Future.wait([
        freeBookService.searchFreeBooks(query),
        lookupService.search(query),
      ]);

      final freeResults = futures[0];
      final regularResults = futures[1];

      // Merge and deduplicate by title/author
      final combined = <BookMetadata>[];
      final seenKeys = <String>{};

      for (final book in [...freeResults, ...regularResults]) {
        final key =
            '${book.title.toLowerCase().trim()}_${book.authors.join(',').toLowerCase().trim()}';
        if (!seenKeys.contains(key)) {
          seenKeys.add(key);
          combined.add(book);
        } else if (book.freePdfUrl != null) {
          // If already added but this one has a free PDF, replace with enriched version
          final existingIdx = combined.indexWhere((b) =>
              '${b.title.toLowerCase().trim()}_${b.authors.join(',').toLowerCase().trim()}' ==
              key);
          if (existingIdx != -1 && combined[existingIdx].freePdfUrl == null) {
            combined[existingIdx] = combined[existingIdx].copyWith(
              freePdfUrl: book.freePdfUrl,
              source: book.source,
            );
          }
        }
      }

      if (mounted) {
        setState(() {
          _results = combined;
          _isLoading = false;
          if (combined.isEmpty) {
            _errorMessage =
                'No books found for "$query". Try another search term.';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Search failed: $e';
        });
      }
    }
  }

  Future<String?> _selectTargetShelf() async {
    final shelfDao = ref.read(shelfDaoProvider);
    final shelves = await shelfDao.getAllShelves();
    if (shelves.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please create a shelf first!')),
        );
      }
      return null;
    }

    if (widget.initialShelfId != null) {
      return widget.initialShelfId;
    }

    if (!mounted) return null;

    return await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select Shelf'),
        children: shelves
            .map(
              (s) => SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(s.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(s.name, style: const TextStyle(fontSize: 16)),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Future<Book?> _saveBookToDatabase({
    required BookMetadata metadata,
    required String shelfId,
    String? localPdfPath,
    String? preloadedCoverPath,
    bool allowDuplicate = false,
  }) async {
    final bookDao = ref.read(bookDaoProvider);
    final shelfDao = ref.read(shelfDaoProvider);
    final storage = ref.read(imageStorageHelperProvider);

    if (!allowDuplicate) {
      final duplicate = await bookDao.findDuplicateBook(
        isbn: metadata.isbn13,
        title: metadata.title,
        authors: metadata.authors,
      );
      if (duplicate != null && mounted) {
        final addAnyway = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Duplicate Book Detected'),
            content: Text(
              '"${duplicate.title}" is already in your library. Add another copy anyway?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Skip'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Add Anyway'),
              ),
            ],
          ),
        );
        if (addAnyway != true) return null;
      }
    }

    final bookId = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    final spineColors = ColorExtractor.generateFromTitle(metadata.title);

    // Save cover if available and not already downloaded in parallel
    String? coverPath = preloadedCoverPath;
    if (coverPath == null &&
        metadata.coverUrl != null &&
        metadata.coverUrl!.isNotEmpty) {
      try {
        coverPath = await storage.downloadAndSaveCover(metadata.coverUrl!);
      } catch (_) {}
    }

    final pages = metadata.pageCount ?? 250;
    final format = metadata.freePdfUrl != null || localPdfPath != null
        ? BookFormat.ebook.id
        : BookFormat.paperback.id;

    final companion = BooksCompanion.insert(
      id: bookId,
      isbn13: drift.Value(metadata.isbn13),
      title: metadata.title,
      subtitle: drift.Value(metadata.subtitle),
      description: drift.Value(metadata.description),
      publisher: drift.Value(metadata.publisher),
      publishYear: drift.Value(metadata.publishYear),
      authors: jsonEncode(
          metadata.authors.isNotEmpty ? metadata.authors : ['Unknown Author']),
      pageCount: drift.Value(pages),
      format: drift.Value(format),
      status: ReadingStatus.tbr.id,
      coverPath: drift.Value(coverPath),
      pdfPath: drift.Value(localPdfPath),
      lastReadPage: const drift.Value(1),
      spineColorHex: spineColors.spineColorHex,
      spineTextHex: spineColors.spineTextHex,
      createdAt: now,
      updatedAt: now,
    );

    await bookDao.insertBook(companion);

    // Insert ShelfItem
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

    return await bookDao.getBookById(bookId);
  }

  Future<void> _handleDownloadAndRead(BookMetadata metadata) async {
    if (metadata.freePdfUrl == null) return;

    final shelfId = await _selectTargetShelf();
    if (shelfId == null || !mounted) return;

    // Show download progress dialog
    final freeBookService = ref.read(freeBookServiceProvider);
    final storage = ref.read(imageStorageHelperProvider);
    final tempBookId = _uuid.v4();

    // Kick off cover download in parallel with the book file to eliminate sequential delays
    final coverDownloadFuture = (metadata.coverUrl != null &&
            metadata.coverUrl!.isNotEmpty)
        ? storage.downloadAndSaveCover(metadata.coverUrl!).catchError((_) => '')
        : Future<String?>.value(null);

    double progress = 0.0;
    StateSetter? dialogSetState;

    var progressDialogOpen = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          dialogSetState = setDialogState;
          return AlertDialog(
            title: const Text('Downloading Free Book...'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: progress > 0 ? progress : null),
                const SizedBox(height: 12),
                Text(
                  progress > 0
                      ? '${(progress * 100).toStringAsFixed(0)}%'
                      : 'Connecting to fast mirror...',
                ),
              ],
            ),
          );
        },
      ),
    );

    try {
      final localPdfPath = await freeBookService.downloadAndSavePdf(
        metadata.freePdfUrl!,
        tempBookId,
        onProgress: (count, total) {
          if (total > 0 && dialogSetState != null) {
            dialogSetState!(() {
              progress = count / total;
            });
          }
        },
      );

      // Collect the preloaded cover (running concurrently during book download)
      String? preloadedCoverPath;
      try {
        final res =
            await coverDownloadFuture.timeout(const Duration(seconds: 3));
        if (res != null && res.isNotEmpty) {
          preloadedCoverPath = res;
        }
      } catch (_) {}

      if (progressDialogOpen && mounted) {
        progressDialogOpen = false;
        Navigator.of(context).pop(); // dismiss loading dialog
      }

      final book = await _saveBookToDatabase(
        metadata: metadata,
        shelfId: shelfId,
        localPdfPath: localPdfPath,
        preloadedCoverPath: preloadedCoverPath,
      );

      if (book != null && mounted) {
        final isEpub = localPdfPath.toLowerCase().endsWith('.epub');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEpub
                  ? '"${book.title}" added with free eBook! Opening reader...'
                  : '"${book.title}" added with free PDF! Opening reader...',
            ),
          ),
        );
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => isEpub
                ? EpubReaderScreen(book: book)
                : PdfReaderScreen(book: book),
          ),
        );
      }
    } catch (e) {
      if (progressDialogOpen && mounted) {
        progressDialogOpen = false;
        Navigator.of(context).pop(); // dismiss dialog
      }
      if (mounted) {
        final errorMsg = e.toString().contains('401') ||
                e.toString().contains('403')
            ? 'This book is restricted by the online archive (borrow-only). You can upload your own PDF/EPUB anytime!'
            : 'Failed to download free book: $e';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg)),
        );
      }
    }
  }

  Future<void> _handleUploadMyPdf(BookMetadata metadata) async {
    final shelfId = await _selectTargetShelf();
    if (shelfId == null || !mounted) return;

    final storage = ref.read(imageStorageHelperProvider);
    final localPdfPath = await storage.pickAndSavePdf();

    if (localPdfPath == null) return; // User cancelled

    final book = await _saveBookToDatabase(
      metadata: metadata,
      shelfId: shelfId,
      localPdfPath: localPdfPath,
    );

    if (book != null && mounted) {
      final isEpub = localPdfPath.toLowerCase().endsWith('.epub');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEpub
                ? '"${book.title}" added with uploaded eBook! 📖'
                : '"${book.title}" added with uploaded PDF! 📖',
          ),
        ),
      );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => isEpub
              ? EpubReaderScreen(book: book)
              : PdfReaderScreen(book: book),
        ),
      );
    }
  }

  Future<void> _handleAddBookOnly(BookMetadata metadata) async {
    final shelfId = await _selectTargetShelf();
    if (shelfId == null || !mounted) return;

    final book = await _saveBookToDatabase(
      metadata: metadata,
      shelfId: shelfId,
    );

    if (book != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${book.title}" added to shelf! 📚')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filterFreeOnly
        ? _results.where((b) => b.freePdfUrl != null).toList()
        : _results;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & Explore Books'),
      ),
      body: Column(
        children: [
          // Search Input Bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _performSearch(),
                    decoration: InputDecoration(
                      hintText: 'Search by Title, Author, or ISBN...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {
                                  _results = [];
                                  _errorMessage = null;
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 14.0),
                  ),
                  onPressed: _performSearch,
                  child: const Text('Search'),
                ),
              ],
            ),
          ),

          // Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Row(
              children: [
                ChoiceChip(
                  showCheckmark: false,
                  label: const Text('All Books'),
                  selected: !_filterFreeOnly,
                  onSelected: (_) {
                    setState(() => _filterFreeOnly = false);
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  showCheckmark: false,
                  avatar: const Icon(Icons.auto_stories, size: 16),
                  label: const Text('Free to Read (PDF/eBook)'),
                  selected: _filterFreeOnly,
                  onSelected: (_) {
                    setState(() => _filterFreeOnly = true);
                  },
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.rss_feed, size: 16),
                  label: const Text('OPDS / Calibre Server'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const OpdsBrowserScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),

          // Body Results
          Expanded(
            child: _buildResultBody(filteredList),
          ),
        ],
      ),
    );
  }

  Widget _buildResultBody(List<BookMetadata> list) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
                'Searching Standard Ebooks, Gutenberg, OpenLibrary & Internet Archive...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      );
    }

    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_stories, size: 64, color: Colors.amber.shade700),
              const SizedBox(height: 12),
              const Text(
                'Explore Free Books & Open Libraries',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Search across Standard Ebooks, Project Gutenberg, OpenLibrary, and Internet Archive, or browse popular free classics.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.explore, size: 18),
                label: const Text('Browse Popular Free Classics'),
                onPressed: _loadPopularFreeBooks,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12.0),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final book = list[index];
        final hasFreePdf =
            book.freePdfUrl != null && book.freePdfUrl!.isNotEmpty;
        final isEpub = book.freePdfUrl?.toLowerCase().contains('epub') == true;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cover Thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(6.0),
                  child: Container(
                    width: 70,
                    height: 105,
                    color: Colors.grey.shade300,
                    child: book.coverUrl != null
                        ? CachedNetworkImage(
                            imageUrl: book.coverUrl!,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => const Center(
                                child:
                                    CircularProgressIndicator(strokeWidth: 2)),
                            errorWidget: (_, __, ___) => const Center(
                              child: Icon(Icons.book,
                                  size: 32, color: Colors.grey),
                            ),
                          )
                        : const Center(
                            child:
                                Icon(Icons.book, size: 32, color: Colors.grey),
                          ),
                  ),
                ),
                const SizedBox(width: 12),

                // Book Details & Actions
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Free badge
                      if (hasFreePdf)
                        Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.shade800,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.auto_stories,
                                  size: 12, color: Colors.white),
                              const SizedBox(width: 4),
                              Text(
                                isEpub ? 'FREE EPUB' : 'FREE PDF',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        book.authors.isNotEmpty
                            ? book.authors.join(', ')
                            : 'Unknown Author',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (book.publishYear != null)
                            Text(
                              book.publishYear!,
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade600),
                            ),
                          if (book.publishYear != null &&
                              (book.pageCount != null || book.source != null))
                            Text(
                              '•',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade500),
                            ),
                          if (book.pageCount != null)
                            Text(
                              '${book.pageCount} pages',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade600),
                            ),
                          if (book.pageCount != null && book.source != null)
                            Text(
                              '•',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade500),
                            ),
                          if (book.source != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: book.source == 'Standard Ebooks'
                                    ? Colors.amber.shade900.withOpacity(0.15)
                                    : Colors.blueGrey.shade100.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                book.source!,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: book.source == 'Standard Ebooks'
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: book.source == 'Standard Ebooks'
                                      ? Colors.amber.shade900
                                      : Colors.blueGrey.shade700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Action Buttons
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (hasFreePdf)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade700,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 8),
                                textStyle: const TextStyle(
                                    fontSize: 12, fontFamily: 'Roboto'),
                              ),
                              icon: const Icon(Icons.download, size: 16),
                              label: Text(
                                  isEpub ? 'Read Free EPUB' : 'Read Free PDF'),
                              onPressed: () => _handleDownloadAndRead(book),
                            ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              textStyle: const TextStyle(
                                  fontSize: 12, fontFamily: 'Roboto'),
                            ),
                            icon: const Icon(Icons.shelves, size: 16),
                            label: const Text('Add to Shelf'),
                            onPressed: () => _handleAddBookOnly(book),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              textStyle: const TextStyle(
                                  fontSize: 12, fontFamily: 'Roboto'),
                            ),
                            icon: const Icon(Icons.upload_file, size: 16),
                            label: const Text('Upload PDF'),
                            onPressed: () => _handleUploadMyPdf(book),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
